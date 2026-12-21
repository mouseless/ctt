module Ctt::Functions
  alias Entry = {String, Trees::Value}
  alias Listed = Trees::Value | Trees::Node | Entry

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
    item : Listed? = nil,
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
    nodes : Array(Trees::Node) = [] of Trees::Node,
    error : Error? = nil,
    entry : Entry? = nil,
    text : Bool = false,
    named : Bool = false,
    items : Array(Listed)? = nil do
    def self.new(raw : Trees::Value::Type, nodes : Array(Trees::Node) = [] of Trees::Node, entry : Entry? = nil)
      new(Trees::Value.new(raw), nodes, entry: entry)
    end

    def self.of(item : Listed) : Result
      case item
      in Trees::Node  then new(nodes: [item])
      in Entry        then new(item[1], entry: item)
      in Trees::Value then new(item)
      end
    end
  end

  def self.listed(item : Trees::Item) : Listed
    case item
    in Trees::Node  then item
    in Trees::Entry then item.key.try { |key| {key, item.value} } || item.value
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

  def self.mismatch(call : Declarations::Value, argument : Declarations::Value, item : Trees::Value) : Result
    shown = Attributes::DataType.shown(item)
    tip = Attributes::DataType.of(item).try { |misfit| tip(argument, misfit, TextFunction::TEXT) }
    taken = [Schemas::Schema::TYPE_STRING]
    error = Attributes::TypeMismatchError.new(argument.position, "#{call.text}()", taken, shown, tip)

    Result.new(error: error)
  end

  def self.items(given : Trees::Value) : Array(Trees::Value)
    given.items || [given]
  end

  def self.whole(given : Trees::Value) : Int64?
    given.as_i? || given.as_f?.try { |number| number.to_i64 if number == number.to_i64 }
  end

  def self.bare_value(result : Result) : Trees::Value?
    given = result.value
    given if result.nodes.empty? && !blank?(given)
  end

  def self.listed_value(result : Result) : Trees::Value?
    given = result.value
    given if result.nodes.empty? && given && !given.none?
  end

  def self.key(written : Declarations::Value, context : Context) : String | Error
    key?(written, context) ||
      NoKeyError.new(written.position, written.to_s, context.node, written.args.first?.try(&.text))
  end

  def self.key?(written : Declarations::Value, context : Context) : String | Error | Nil
    result = written.evaluate(context)
    result.error.try { |error| return error }

    given = result.value
    if blank?(given) && (found = result.nodes.first?)
      return KeyTypeError.new(written.position, written.to_s, "#{found.node_type.keyword} '#{found.shown_ref_id}'")
    end
    given = given || return nil

    given.as_s? || key_error(written, context.node, given)
  end

  def self.keys(written : Declarations::Value, context : Context) : Array(String) | Error
    keys(written, context) { nil }
  end

  def self.keys(written : Declarations::Value, context : Context, & : -> Error?) : Array(String) | Error
    result = written.evaluate(context)
    result.error.try { |error| return error }
    yield.try { |error| return error } if result.value.try(&.json?)

    given = result.value
    if blank?(given) && (found = result.nodes.first?)
      return KeyTypeError.new(written.position, written.to_s, "#{found.node_type.keyword} '#{found.shown_ref_id}'")
    end
    given = given || return [] of String

    (given.as_a? || [given]).compact_map do |item|
      next if item.none?

      item.as_s? || return key_error(written, context.node, item)
    end
  end

  private def self.key_error(call : Declarations::Value, node : Trees::Node, given : Trees::Value) : Error
    shown = case raw = given.raw
            when Int64, Float64 then "the number #{raw}"
            when Bool           then "the boolean #{raw}"
            when Array          then "a list"
            else                     "a hash"
            end

    KeyTypeError.new(call.position, call.to_s, shown)
  end

  private def self.blank?(given : Trees::Value?) : Bool
    given.nil? || given.none? || given.as_a?.try(&.empty?) || false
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
