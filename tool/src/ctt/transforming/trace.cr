module Ctt::Transforming
  record TraceEntry, verb : String, subject : String, rule : Syntax::Rule?, order : String?, paths : Array(Int32),
    value : String?, rank : Int32 = -1, unchanged : Bool = false, written : String? = nil
  record TracedRule, rule : Syntax::Rule, order : String, changing : Bool = false

  class Trace
    FROM_TREE = "from the model"
    EDITED    = "edited"

    getter rules : Array(TracedRule)
    getter? recording : Bool

    def initialize(@rules : Array(TracedRule), @recording : Bool, @watched : Array(Domain::Node) = [] of Domain::Node)
      @entries = {} of Domain::Node => Array(TraceEntry)
      @changing = @rules.select(&.changing).map(&.rule.position).to_set.as(Set(Position))
      @snapshots = Set(Position).new
      @misses = {} of {Position, Int32} => Array({Int32, Selectors::Miss})
      @ranks = {} of Position => Int32
      @name_ranks = {} of {Position, String} => Int32
      @rank = -1
    end

    def reach(step : Step, rank : Int32) : Nil
      return unless recording?

      @rank = rank
      @ranks[step.rule.position] ||= rank
      @name_ranks[{step.rule.position, Domain::Naming.kebab(step.name)}] ||= rank
    end

    def rank(rule : Syntax::Rule) : Int32
      @ranks[rule.position]? || -1
    end

    def rank(rule : Syntax::Rule, name : String) : Int32
      @name_ranks[{rule.position, Domain::Naming.kebab(name)}]? || rank(rule)
    end

    def snapshot(step : Step) : Nil
      at = step.rule.position
      return if @watched.empty? || !@changing.includes?(at) || !@snapshots.add?(at)

      @watched.each { |node| @misses[{at, node.index}] = step.rule.misses(node) }
    end

    def misses(rule : Syntax::Rule, node : Domain::Node) : Array({Int32, Selectors::Miss})?
      @misses[{rule.position, node.index}]?
    end

    def start_field(node : Domain::Node, name : String) : Nil
      return unless recording?
      return if entries(node).any?(&.subject.==(name))

      node.field(name).try { |value| log(node, TraceEntry.new(FROM_TREE, name, nil, nil, [] of Int32, value.to_json)) }
    end

    def record(node : Domain::Node, step : Step, verb : String, value : String? = nil, unchanged : Bool = false) : Nil
      return unless recording?

      entry = TraceEntry.new(verb, step.name, step.rule, step.order, step.paths(node), value, unchanged: unchanged,
        written: written(step.declaration.value))
      log(node, entry)
    end

    private def written(value : Syntax::Value) : String?
      case value.kind
      when .null?, .empty?, .call? then value.to_s
      end
    end

    private def log(node : Domain::Node, entry : TraceEntry) : Nil
      (@entries[node] ||= [] of TraceEntry) << (entry.rule ? entry.copy_with(rank: @rank) : entry)
    end

    def entries(node : Domain::Node) : Array(TraceEntry)
      @entries[node]? || [] of TraceEntry
    end
  end
end
