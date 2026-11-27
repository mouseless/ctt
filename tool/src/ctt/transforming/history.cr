module Ctt::Transforming
  enum Action
    Init
    Add
    Edit
    Remove
  end

  record HistoryLine,
    action : Action,
    subject : String,
    rule : Syntax::Rule?,
    order : String?,
    paths : Array(Int32),
    value : String?,
    rank : Int32 = -1,
    unchanged : Bool = false,
    written : String? = nil,
    config : Position? = nil,
    standing : Bool = false,
    attached : Trees::Node? = nil
  record HistoryRule, rule : Syntax::Rule, order : String, changing : Bool = false

  class History
    def self.init(name : String, value : JSON::Any?) : HistoryLine?
      value.try { |held| HistoryLine.new(Action::Init, name, nil, nil, [] of Int32, held.to_json) }
    end

    getter rules : Array(HistoryRule)
    getter? recording : Bool

    def initialize(
      @rules : Array(HistoryRule), @recording : Bool,
      @watched : Array(Trees::Node) = [] of Trees::Node,
    )
      @entries = {} of Trees::Node => Array(HistoryLine)
      @changing = @rules.select(&.changing).map(&.rule.position).to_set.as(Set(Position))
      @snapshots = Set(Position).new
      @misses = {} of {Position, Int32} => Array({Int32, Selectors::Miss})
      @first_ranks = {} of Position => {Int32, Int32}
      @later_name_ranks = {} of {Position, Int32} => Int32
      @rank = -1
    end

    def reach(step : Declarations::Step, rank : Int32) : Nil
      return unless recording?

      @rank = rank
      at = step.rule.position
      _, first_name = @first_ranks[at] ||= {rank, step.name_id}
      @later_name_ranks[{at, step.name_id}] ||= rank unless step.name_id == first_name
    end

    def rank(rule : Syntax::Rule, name : String) : Int32
      first, first_name = @first_ranks[rule.position]? || return -1
      name_id = name.naming.id
      return first if name_id == first_name

      @later_name_ranks[{rule.position, name_id}]? || first
    end

    def snapshot(step : Declarations::Step) : Nil
      at = step.rule.position
      return if @watched.empty? || !@changing.includes?(at) || !@snapshots.add?(at)

      @watched.each { |node| @misses[{at, node.index}] = step.rule.misses(node) }
    end

    def misses(rule : Syntax::Rule, node : Trees::Node) : Array({Int32, Selectors::Miss})?
      @misses[{rule.position, node.index}]?
    end

    def start_attribute(node : Trees::Node, name : String) : Nil
      return unless recording?
      return if entries(node).any?(&.subject.==(name))

      History.init(name, node.attribute_value(name)).try { |entry| log(node, entry) }
    end

    def record(
      node : Trees::Node, step : Declarations::Step, action : Action,
      value : String? = nil,
      unchanged : Bool = false,
      attached : Trees::Node? = nil,
    ) : Nil
      return unless recording?

      entry = HistoryLine.new(action, step.name, step.rule, step.order, step.paths(node), value, unchanged: unchanged,
        written: (written(step.declaration.value) unless attached), attached: attached)
      log(node, entry)
    end

    private def written(value : Syntax::Value) : String?
      case value.kind
      when .null?, .empty?, .call? then value.to_s
      end
    end

    private def log(node : Trees::Node, entry : HistoryLine) : Nil
      (@entries[node] ||= [] of HistoryLine) << (entry.rule ? entry.copy_with(rank: @rank) : entry)
    end

    def entries(node : Trees::Node) : Array(HistoryLine)
      @entries[node]? || [] of HistoryLine
    end
  end
end
