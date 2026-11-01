module Bake::Baking
  # One change to a member; `paths` are the selectors of the rule's list that
  # matched it when the change was made.
  # `value` is a property's value as JSON, from a sheet or the model;
  # `multiple` says the annotation keeps every add.
  record TraceEntry, verb : String, subject : String, rule : Syntax::Rule?, order : String?, paths : Array(Int32), value : String?,
    multiple : Bool = false
  # `order` is the rule's own, by its first declaration; `configure` where
  # its property sets sit. `changing` says whether it matches can change
  # during the run: its selectors read annotations, or it edits one.
  record TracedRule, rule : Syntax::Rule, order : String, configure : String, changing : Bool = false

  # Every change per member, recorded only when `recording?`.
  class Trace
    FROM_MODEL = "from the model"
    SET        = "set"

    getter rules : Array(TracedRule)
    getter? recording : Bool

    def initialize(@rules : Array(TracedRule), @recording : Bool)
      @entries = {} of Domain::Member => Array(TraceEntry)
      @changing = @rules.select(&.changing).map(&.rule.position).to_set.as(Set(Position))
      @snapshots = Set({Position, Bool}).new
      @misses = {} of {Position, Bool, Domain::Member} => Array({Int32, Filters::Miss})
      @lacking = {} of {Position, Domain::Member} => Filters::Miss
    end

    # Before a changing rule's first step in each phase, every member's
    # misses as they are then, and for an edit, the members still without
    # its annotation: --why-not answers from these, not the final model.
    def snapshot(step : Step, members : Array(Domain::Member)) : Nil
      configure = step.action.set?
      at = step.rule.position
      return unless recording? && @changing.includes?(at) && @snapshots.add?({at, configure})

      edited = Filters::AnnotationFilter.new(Domain::Naming.kebab(step.name), at) if configure && step.parent.nil?
      members.each do |member|
        @misses[{at, configure, member}] = step.rule.misses(member)
        @lacking[{at, member}] = edited.failure(member) if edited && !edited.matches?(member)
      end
    end

    # The rule's misses when it ran, in the build or configure phase; nil
    # when nothing was recorded, since the final model gives the same.
    def misses(rule : Syntax::Rule, configure : Bool, member : Domain::Member) : Array({Int32, Filters::Miss})?
      @misses[{rule.position, configure, member}]?
    end

    # Why an edit's member had no annotation to configure when it ran; the
    # block answers from the final model when nothing was recorded.
    def lacking(rule : Syntax::Rule, member : Domain::Member, & : -> Filters::Miss?) : Filters::Miss?
      return yield unless @snapshots.includes?({rule.position, true})

      @lacking[{rule.position, member}]?
    end

    def start(member : Domain::Member) : Nil
      return unless recording?

      member.annotations.each do |entry|
        name = Domain::Naming.kebab(entry[Domain::Member::NAME].as_s)
        log(member, TraceEntry.new(FROM_MODEL, name, nil, nil, [] of Int32, nil))
        entry.as_h.each do |property, value|
          next if property == Domain::Member::NAME

          log(member, TraceEntry.new(FROM_MODEL, "#{name}.#{property}", nil, nil, [] of Int32, value.to_json))
        end
      end
    end

    def log(member : Domain::Member, entry : TraceEntry) : Nil
      (@entries[member] ||= [] of TraceEntry) << entry
    end

    def entries(member : Domain::Member) : Array(TraceEntry)
      @entries[member]? || [] of TraceEntry
    end
  end
end
