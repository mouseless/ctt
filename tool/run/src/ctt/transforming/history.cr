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
    mapped : Bool = false,
    kept : Bool = false,
    json : Bool = false,
    named : Bool = false,
    slot : Bool = false,
    declared : Position? = nil do
    REORDERING_CALLS = {Functions::Move::NAME, Functions::Sort::NAME}

    def reorders? : Bool
      written.try { |text| REORDERING_CALLS.any? { |call| text.starts_with?("#{call}(") } } || false
    end
  end

  class History
    WRITTEN_CALLS = {
      Functions::Append::NAME,
      Functions::Insert::NAME,
      Functions::Move::NAME,
      Functions::Remove::NAME,
      Functions::Sort::NAME,
    }

    def self.init(node : Trees::Node, name : String, value : Trees::Value?) : HistoryLine?
      return held_init(node, name) unless value

      HistoryLine.new(
        Action::Init, name, nil, nil, [] of Int32, shown(node, name, value),
        json: json?(value), named: !named(node, name, value).nil?,
      )
    end

    private def self.held_init(node : Trees::Node, name : String) : HistoryLine?
      node.child(name).try { |child| HistoryLine.new(Action::Init, name, nil, nil, [] of Int32, nil, built: child) }
    end

    def self.json?(value : Trees::Value) : Bool
      value.json? || value.items.try(&.any?(&.json?)) || false
    end

    def self.named(node : Trees::Node, name : String, value : Trees::Value) : String?
      text = value.as_s? || return nil

      text if node.node_type.attribute_named(name).try(&.enum_type).try(&.lists?(text))
    end

    def self.shown(node : Trees::Node, name : String, value : Trees::Value, items : Bool = false) : String
      named(node, name, value).try { |listed| return listed }
      return json_written(value).to_json if value.json?

      if list = value.as_a?
        return value.to_json if list.none?(&.json?)
        return written(list.first).to_json if items && list.size == 1

        return list.map { |item| written(item) }.to_json
      end
      hash = value.as_h? || return value.to_json
      return value.to_json if hash.each_value.none?(&.json?)

      hash.transform_values { |item| written(item) }.to_json
    end

    private def self.written(item : Trees::Value) : String | Trees::Value
      item.json? ? json_written(item) : item
    end

    def self.json_written(value : Trees::Value) : String
      "#{Syntax::Value::WORD_JSON}(#{value.to_json})"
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

    def reach(declaration : Declarations::Declaration, rank : Int32) : Nil
      return unless recording?

      @rank = rank
      at = declaration.rule.position
      _, first_name = @first_ranks[at] ||= {rank, declaration.name_id}
      @later_name_ranks[{at, declaration.name_id}] ||= rank unless declaration.name_id == first_name
    end

    def snapshot(declaration : Declarations::Declaration, state : RunState) : Nil
      @snapshots.try(&.take(declaration, state))
    end

    def start_attribute(node : Trees::Node, name : String) : Nil
      return unless recording?
      return if entries(node).any?(&.subject.==(name))

      History.init(node, name, node.attribute_value(name)).try { |entry| log(node, entry) }
    end

    def record(
      node : Trees::Node, declaration : Declarations::Declaration, action : Action,
      value : String | Trees::Value | Nil = nil,
      unchanged : Bool = false,
      attached : Trees::Attachment? = nil,
      built : Trees::Node? = nil,
      mapped : Bool = false,
      kept : Bool = false,
      slot : Bool = false,
    ) : Nil
      return unless recording?

      items = action.add? || action.remove?
      shown = value.is_a?(Trees::Value) ? History.shown(node, declaration.name, value, items) : value
      entry = HistoryLine.new(
        action, declaration.name, declaration.rule, declaration.order, declaration.paths(node), shown,
        unchanged: unchanged,
        written: (written(declaration.syntax.value) unless attached), attached: attached, built: built, mapped: mapped,
        kept: kept, json: value.is_a?(Trees::Value) && History.json?(value),
        named: value.is_a?(Trees::Value) && !History.named(node, declaration.name, value).nil?, slot: slot,
        declared: declaration.syntax.position,
      )
      log(node, entry)
    end

    def record_far(
      node : Trees::Node, declaration : Declarations::Declaration, near : Trees::Node,
      subject : String, action : Action,
      value : String? = nil,
      built : Trees::Node? = nil,
    ) : Nil
      return unless recording?

      paths = declaration.paths(near)
      declared = declaration.syntax.position
      entry = HistoryLine.new(
        action, subject, declaration.rule, declaration.order, paths, value,
        built: built, declared: declared,
      )

      log(node, entry)
    end

    private def written(value : Syntax::Value) : String?
      case value.kind
      when .none?, .empty? then value.to_s
      when .name?          then value.to_s if value.auto?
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
