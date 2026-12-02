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
    attached : Trees::Attachment? = nil,
    built : Trees::Node? = nil,
    mapped : Bool = false

  class History
    WRITTEN_CALLS = {Functions::Append::NAME, Functions::Remove::NAME}

    def self.init(name : String, value : JSON::Any?) : HistoryLine?
      value.try { |held| HistoryLine.new(Action::Init, name, nil, nil, [] of Int32, held.to_json) }
    end

    getter rules : Array(HistoryRule)
    getter? recording : Bool

    def initialize(
      @rules : Array(HistoryRule), @recording : Bool,
      @snapshots : MissSnapshots? = nil,
    )
      @entries = {} of Trees::Node => Array(HistoryLine)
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

    def snapshot(step : Declarations::Step) : Nil
      @snapshots.try(&.take(step))
    end

    def start_attribute(node : Trees::Node, name : String) : Nil
      return unless recording?
      return if entries(node).any?(&.subject.==(name))

      History.init(name, node.attribute_value(name)).try { |entry| log(node, entry) }
    end

    def record(
      node : Trees::Node, step : Declarations::Step, action : Action,
      value : String | JSON::Any | Nil = nil,
      unchanged : Bool = false,
      attached : Trees::Attachment? = nil,
      built : Trees::Node? = nil,
      mapped : Bool = false,
    ) : Nil
      return unless recording?

      shown = value.is_a?(JSON::Any) ? value.to_json : value
      entry = HistoryLine.new(action, step.name, step.rule, step.order, step.paths(node), shown, unchanged: unchanged,
        written: (written(step.declaration.value) unless attached), attached: attached, built: built, mapped: mapped)
      log(node, entry)
    end

    private def written(value : Syntax::Value) : String?
      case value.kind
      when .null?, .empty? then value.to_s
      when .call?          then value.to_s if WRITTEN_CALLS.includes?(value.text)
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
