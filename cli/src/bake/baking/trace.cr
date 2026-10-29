module Bake::Baking
  # One change to a member; `paths` are the selectors of the rule's list that
  # matched it when the change was made.
  record TraceEntry, verb : String, subject : String, rule : Syntax::Rule?, order : String?, paths : Array(Int32)
  record TracedRule, rule : Syntax::Rule, order : String

  # Every change per member, recorded only when `recording?`.
  class Trace
    FROM_MODEL = "from the model"

    getter rules : Array(TracedRule)
    getter? recording : Bool

    def initialize(@rules : Array(TracedRule), @recording : Bool)
      @entries = {} of Domain::Member => Array(TraceEntry)
    end

    def start(member : Domain::Member) : Nil
      return unless recording?

      member.annotation_names.each do |existing|
        log(member, TraceEntry.new(FROM_MODEL, Domain::Naming.kebab(existing), nil, nil, [] of Int32))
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
