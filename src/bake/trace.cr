module Bake
  record TraceEntry, verb : String, subject : String, rule : Rule?

  class Trace
    FROM_MODEL = "from the model"

    getter rules = [] of Rule

    def initialize
      @entries = {} of Member => Array(TraceEntry)
    end

    def start(member : Member) : Nil
      member.annotations.each do |existing|
        log(member, TraceEntry.new(FROM_MODEL, Naming.kebab(existing.name), nil))
      end
    end

    def log(member : Member, entry : TraceEntry) : Nil
      (@entries[member] ||= [] of TraceEntry) << entry
    end

    def entries(member : Member) : Array(TraceEntry)
      @entries[member]? || [] of TraceEntry
    end
  end
end
