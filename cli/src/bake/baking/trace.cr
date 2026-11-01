module Bake::Baking
  # One change to a member; `paths` are the selectors of the rule's list that
  # matched it when the change was made.
  # `value` is a property's value as JSON, from a sheet or the model;
  # `multiple` says the annotation keeps every add.
  record TraceEntry, verb : String, subject : String, rule : Syntax::Rule?, order : String?, paths : Array(Int32), value : String?,
    multiple : Bool = false
  # `order` is the rule's own, by its first declaration; `configure` where
  # its property sets sit.
  record TracedRule, rule : Syntax::Rule, order : String, configure : String

  # Every change per member, recorded only when `recording?`.
  class Trace
    FROM_MODEL = "from the model"
    SET        = "set"

    getter rules : Array(TracedRule)
    getter? recording : Bool

    def initialize(@rules : Array(TracedRule), @recording : Bool)
      @entries = {} of Domain::Member => Array(TraceEntry)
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
