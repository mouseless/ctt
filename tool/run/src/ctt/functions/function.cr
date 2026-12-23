module Ctt::Functions
  alias Entry = {String, Trees::Value}
  NO_CONFIG = {} of String => Trees::Value

  record Context,
    node : Trees::Node,
    ampersand : Trees::Node,
    earlier : Earlier,
    root : Trees::Node? = nil,
    index : Transforming::NodeIndex? = nil,
    place : String? = nil,
    entry : Entry? = nil,
    config : Hash(String, Trees::Value) = NO_CONFIG,
    sourceless : Bool = false,
    holder : Trees::Node? = nil,
    held : Trees::Value? = nil,
    loaded : Bool = false,
    rank : Int32? = nil,
    on_value : Bool = false,
    selecting : Bool = false,
    item : Trees::Item? = nil,
    applying : Applying? = nil,
    missing : MissingItems? = nil,
    listing : Attributes::EnumType? = nil,
    listed : String? = nil do
    def spelled(value : Syntax::Value) : String
      listing.try(&.spelled(value).text) || value.text
    end

    def testing(node : Trees::Node, held : Applying? = nil) : Context
      Context.new(
        node,
        ampersand,
        earlier,
        root,
        index,
        config: config,
        holder: holder,
        rank: rank,
        item: item,
        applying: applying || held || Applying.new(self),
      )
    end

    def self.judging(
      node : Trees::Node,
      config : Hash(String, Trees::Value) = NO_CONFIG,
      rank : Int32? = nil,
    ) : Context
      read = node.attachment.try(&.anchor) || node

      Context.new(read, read, Earlier.new, top(read), config: config, holder: (node if node.attachment), rank: rank)
    end

    def self.top(node : Trees::Node) : Trees::Node
      top = node
      while owner = top.owner
        top = owner
      end

      top
    end

    def at_top : Context
      top = Context.top(node.attachment.try(&.anchor) || node)

      Context.new(top, top, earlier, top, index, config: config, rank: rank)
    end
  end

  class Applying
    getter context : Context

    def initialize(@context : Context)
    end

    def testing(node : Trees::Node) : Context
      context.testing(node, self)
    end
  end

  record Result,
    value : Trees::Value? = nil,
    nodes : Array(Trees::Node) = Trees::Node::NO_NODES,
    error : Error? = nil,
    entry : Entry? = nil,
    text : Bool = false,
    named : Bool = false,
    held : Trees::Items? = nil,
    keyed : Bool = false do
    def self.new(
      raw : Trees::Value::Type,
      nodes : Array(Trees::Node) = Trees::Node::NO_NODES,
      entry : Entry? = nil,
    )
      new(Trees::Value.new(raw), nodes, entry: entry)
    end

    def self.list(items : Array(Trees::Item), hash : Bool = false) : Result
      held = Trees::Items.new(items)
      values = items.count(&.is_a?(Trees::Entry))
      pairs = items.compact_map(&.as?(Trees::Entry).try(&.pair))
      keyed = (hash || !pairs.empty?) && pairs.uniq(&.[0]).size == values

      new(entry: (pairs.first if pairs.size == 1), held: held, keyed: keyed)
    end

    def self.of(item : Trees::Item) : Result
      item.is_a?(Trees::Node) ? new(nodes: item.alone) : new(item.value, entry: item.pair)
    end

    def value : Trees::Value?
      held.try(&.value(keyed)) || @value
    end

    def nodes : Array(Trees::Node)
      held.try(&.nodes) || @nodes
    end

    def listed : Array(Trees::Item)
      held.try(&.all) || (nodes.empty? ? value.try(&.as_items) : nodes.map(&.as(Trees::Item))) || [] of Trees::Item
    end

    def lone_text : String?
      @value.try(&.as_s?) if held.nil? && @nodes.empty?
    end

    def present : Array(Trees::Item)
      taken = listed
      return taken unless taken.any? { |item| item.as?(Trees::Entry).try(&.value.none?) }

      taken.reject { |item| item.as?(Trees::Entry).try(&.value.none?) }
    end

    def with_items(items : Array(Trees::Item)) : Result
      none? ? self : Result.list(items, hash: !value.try(&.as_h?).nil?)
    end

    def bare_value : Trees::Value?
      given = value
      given unless given.nil? || given.none? || !nodes.empty? || given.as_a?.try(&.empty?)
    end

    def node_error(position : Position, call : Declarations::Value) : Error?
      node = nodes.first? || return nil

      Attributes::CustomNodeError.new(position, "#{call.text}()", node.shown_type)
    end

    def none? : Bool
      nodes.empty? && (value.nil? || value.try(&.none?) || false)
    end

    def list? : Bool
      !value.try(&.items).nil?
    end
  end

  def self.listed(call : Declarations::Value, context : Context) : Result
    listed(call.args, context)
  end

  def self.listed(arguments : Array(Declarations::Value), context : Context) : Result
    listed(arguments, context) { nil }
  end

  def self.listed(
    arguments : Array(Declarations::Value),
    context : Context,
    & : Declarations::Value, Trees::Value -> Error?
  ) : Result
    values = [] of Trees::Value
    nodes = [] of Trees::Node
    arguments.each do |argument|
      result = argument.evaluate(context)
      return result if result.error

      nodes.concat(result.nodes)
      given = result.value || next
      yield(argument, given).try { |error| return Result.new(error: error) }
      spread = given.items if argument.kind.call?
      spread ? values.concat(spread) : values << given
    end

    Result.new(values, nodes)
  end

  def self.items(given : Trees::Value) : Array(Trees::Value)
    given.items || [given]
  end

  abstract struct Function
    abstract def evaluate(call : Declarations::Value, context : Context) : Result
  end

  abstract struct ListFunction
    abstract def edit(
      items : Trees::Items?,
      values : Array(Trees::Value),
      call : Declarations::Value,
      context : Context,
    ) : Trees::Items? | Error
    abstract def action : Transforming::Action

    def evaluate(call : Declarations::Value, context : Context) : Result
      Functions.listed(call, context)
    end
  end

  abstract struct ReadingFunction
    abstract def evaluate(call : Declarations::Value, context : Context) : Result
  end
end
