module Ctt::Transforming
  enum Change
    Init
    Add
    Edit
    Remove
  end

  record TraceEntry, change : Change, subject : String, rule : Syntax::Rule?, order : String?, paths : Array(Int32),
    value : String?, rank : Int32 = -1, unchanged : Bool = false, written : String? = nil, config : Position? = nil
  record TracedRule, rule : Syntax::Rule, order : String, changing : Bool = false

  class Trace
    getter rules : Array(TracedRule)
    getter? recording : Bool

    def initialize(@rules : Array(TracedRule), @recording : Bool, @watched : Array(Domain::Node) = [] of Domain::Node)
      @entries = {} of Domain::Node => Array(TraceEntry)
      @changing = @rules.select(&.changing).map(&.rule.position).to_set.as(Set(Position))
      @snapshots = Set(Position).new
      @misses = {} of {Position, Int32} => Array({Int32, Selectors::Miss})
      @first_ranks = {} of Position => {Int32, Int32}
      @later_name_ranks = {} of {Position, Int32} => Int32
      @rank = -1
    end

    def reach(step : Step, rank : Int32) : Nil
      return unless recording?

      @rank = rank
      at = step.rule.position
      _, first_name = @first_ranks[at] ||= {rank, step.name_id}
      @later_name_ranks[{at, step.name_id}] ||= rank unless step.name_id == first_name
    end

    def rank(rule : Syntax::Rule, name : String) : Int32
      first, first_name = @first_ranks[rule.position]? || return -1
      name_id = Domain::Names.id(name)
      return first if name_id == first_name

      @later_name_ranks[{rule.position, name_id}]? || first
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

      Trace.init(name, node.field(name)).try { |entry| log(node, entry) }
    end

    def self.init(name : String, value : JSON::Any?) : TraceEntry?
      value.try { |held| TraceEntry.new(Change::Init, name, nil, nil, [] of Int32, held.to_json) }
    end

    def record(node : Domain::Node, step : Step, change : Change, value : String? = nil, unchanged : Bool = false) : Nil
      return unless recording?

      entry = TraceEntry.new(change, step.name, step.rule, step.order, step.paths(node), value, unchanged: unchanged,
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
