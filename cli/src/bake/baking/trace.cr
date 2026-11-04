module Bake::Baking
  # One change to a member; `paths` are the selectors of the rule's list that
  # matched it when the change was made.
  # `value` is a property's value as JSON, from a sheet or the model;
  # `multiple` says the annotation keeps every add, `instance` which of its
  # instances the change is on; `rank` is the step that made the change, -1
  # for the model. `unchanged` is a hit that changed nothing: a removal with
  # nothing to remove.
  record TraceEntry, verb : String, subject : String, rule : Syntax::Rule?, order : String?, paths : Array(Int32), value : String?,
    multiple : Bool = false, rank : Int32 = -1, instance : UInt64? = nil, unchanged : Bool = false
  # `order` is the rule's own, by its first declaration; `configure` where
  # its property edits sit. `changing` says whether it matches can change
  # during the run: its selectors read annotations, or it edits one.
  record TracedRule, rule : Syntax::Rule, order : String, configure : String, changing : Bool = false

  # Every change per member, recorded only when `recording?`. A replay for
  # misses records instead how changing rules found the `watched` members as
  # they ran.
  class Trace
    FROM_MODEL = "from the model"
    EDITED     = "edited"

    getter rules : Array(TracedRule)
    getter? recording : Bool

    def initialize(@rules : Array(TracedRule), @recording : Bool, @watched : Array(Domain::Member) = [] of Domain::Member)
      @entries = {} of Domain::Member => Array(TraceEntry)
      @changing = @rules.select(&.changing).map(&.rule.position).to_set.as(Set(Position))
      @snapshots = Set({Position, Bool}).new
      @misses = {} of {Position, Bool, Int32} => Array({Int32, Filters::Miss})
      @lacking = {} of {Position, Int32} => Filters::Miss
      @ranks = {} of {Position, Bool} => Int32
      @rank = -1
    end

    # The step about to run, `rank` in the program: what the entries it logs
    # and the rule's misses sort by.
    def reach(step : Step, rank : Int32) : Nil
      return unless recording?

      @rank = rank
      @ranks[{step.rule.position, step.action.edit?}] ||= rank
    end

    # Where the rule first ran in the build or configure phase; -1 if never.
    def rank(rule : Syntax::Rule, configure : Bool) : Int32
      @ranks[{rule.position, configure}]? || -1
    end

    # Before a changing rule's first step in each phase, each watched
    # member's misses as they are then, and for an edit, whether it still
    # lacks the annotation: misses answer from these, not the final model.
    # Members are keyed by index, the same in the run and its replay.
    def snapshot(step : Step) : Nil
      configure = step.action.edit?
      at = step.rule.position
      return if @watched.empty? || !@changing.includes?(at) || !@snapshots.add?({at, configure})

      edited = Filters::AnnotationFilter.new(step.subject, at) if configure && step.parent.nil?
      @watched.each do |member|
        @misses[{at, configure, member.index}] = step.rule.misses(member)
        @lacking[{at, member.index}] = edited.failure(member) if edited && !edited.matches?(member)
      end
    end

    # The rule's misses when it ran, in the build or configure phase; nil
    # when nothing was recorded, since the final model gives the same.
    def misses(rule : Syntax::Rule, configure : Bool, member : Domain::Member) : Array({Int32, Filters::Miss})?
      @misses[{rule.position, configure, member.index}]?
    end

    # Why an edit's member had no annotation to configure when it ran; the
    # block answers from the final model when nothing was recorded.
    def lacking(rule : Syntax::Rule, member : Domain::Member, & : -> Filters::Miss?) : Filters::Miss?
      return yield unless @snapshots.includes?({rule.position, true})

      @lacking[{rule.position, member.index}]?
    end

    def start(member : Domain::Member) : Nil
      return unless recording?

      member.annotations.each do |entry|
        name = Domain::Naming.kebab(entry.name)
        multiple = member.multiple?(entry.name)
        instance = entry.properties.object_id
        log(member, TraceEntry.new(FROM_MODEL, name, nil, nil, [] of Int32, nil, multiple, instance: instance))
        entry.properties.each do |property, value|
          subject = "#{name}.#{Domain::Naming.kebab(property)}"
          log(member, TraceEntry.new(FROM_MODEL, subject, nil, nil, [] of Int32, value.to_json, multiple, instance: instance))
        end
      end
    end

    # The model's value of a field, logged the first time a rule changes it.
    def start_field(member : Domain::Member, name : String, value : JSON::Any) : Nil
      return if entries(member).any?(&.subject.==(name))

      log(member, TraceEntry.new(FROM_MODEL, name, nil, nil, [] of Int32, value.to_json))
    end

    def log(member : Domain::Member, entry : TraceEntry) : Nil
      (@entries[member] ||= [] of TraceEntry) << (entry.rule ? entry.copy_with(rank: @rank) : entry)
    end

    def entries(member : Domain::Member) : Array(TraceEntry)
      @entries[member]? || [] of TraceEntry
    end
  end
end
