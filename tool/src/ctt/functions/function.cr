module Ctt::Functions
  alias Earlier = Hash({Domain::Node, String}, JSON::Any?)

  alias Entry = {String, JSON::Any}

  record Customs, names : Set(String) = Set(String).new, ruled : Set(String) = Set(String).new,
    config : Hash(String, Syntax::CustomSetting) = {} of String => Syntax::CustomSetting

  record Context, node : Domain::Node, ampersand : Domain::Node, earlier : Earlier, root : Domain::Node? = nil,
    index : Transforming::NodeIndex? = nil, place : String? = nil, entry : Entry? = nil,
    config : Hash(String, JSON::Any) = {} of String => JSON::Any
  record Result, value : JSON::Any? = nil, nodes : Array(Domain::Node) = [] of Domain::Node, error : Error? = nil,
    entry : Entry? = nil
  record Checking, node_type : Domain::NodeType?, selectors : Transforming::SelectorChecker,
    place : Syntax::ContentPlace? = nil do
    def schema : Domain::Schema?
      selectors.schema
    end

    def customs : Customs
      selectors.customs
    end
  end

  abstract struct Function
    MANY = Int32::MAX

    abstract def arguments : Range(Int32, Int32)
  end

  abstract struct ListFunction < Function
    abstract def calls : Enumerable(String)

    abstract def check(
      declaration : Syntax::Declaration,
      items : Array(String)?,
      checking : Checking,
      nodes : Bool = false,
    ) : Nil

    abstract def apply(held : Array(JSON::Any)?, values : Array(JSON::Any)) : JSON::Any?
    abstract def change : Transforming::Change
  end

  abstract struct ReadingFunction < Function
    abstract def check(call : Syntax::Value, checking : Checking) : Nil
    abstract def given(call : Syntax::Value, checking : Checking) : Given?
    abstract def evaluate(call : Syntax::Value, context : Context) : Result

    def fallbacks(call : Syntax::Value) : Array(Syntax::Value)
      [] of Syntax::Value
    end
  end

  FUNCTIONS = {
    Append::NAME  => Append.new.as(Function),
    Remove::NAME  => Remove.new.as(Function),
    Select::NAME  => Select.new.as(Function),
    First::NAME   => First.new.as(Function),
    Last::NAME    => Last.new.as(Function),
    Attr::NAME    => Attr.new.as(Function),
    Keys::NAME    => Keys.new.as(Function),
    Content::NAME => Content.new.as(Function),
    Key::NAME     => Key.new.as(Function),
    Value::NAME   => Value.new.as(Function),
    Var::NAME     => Var.new.as(Function),
  }

  def self.built?(name : String) : Bool
    FUNCTIONS.has_key?(name)
  end

  def self.[](name : String) : Function
    FUNCTIONS[name]
  end

  def self.list(call : Syntax::Value) : ListFunction?
    FUNCTIONS[call.text]?.as?(ListFunction) if call.kind.call?
  end

  def self.reading(call : Syntax::Value) : ReadingFunction?
    FUNCTIONS[call.text]?.as?(ReadingFunction) if call.kind.call?
  end

  def self.reading?(call : Syntax::Value) : Bool
    !reading(call).nil?
  end

  def self.checked_list(call : Syntax::Value) : ListFunction?
    function = list(call) || return nil
    check_count(call, function)

    function
  end

  def self.check(call : Syntax::Value, checking : Checking) : Nil
    return check_literal(call, checking) unless call.kind.call?

    function = reading(call) || unbuilt(call)
    check_count(call, function)

    function.check(call, checking)
  end

  private def self.check_literal(value : Syntax::Value, checking : Checking) : Nil
    return unless value.kind.name?
    return if Transforming::ValueChecker.null?(value)
    return if checking.schema.try(&.node_type(value.text))

    Transforming::ValueChecker.quoted(value)
  end

  def self.null_argument(call : Syntax::Value) : Syntax::Value?
    return nil unless call.kind.call?

    (call.args + call.from).each do |argument|
      return argument if Transforming::ValueChecker.null?(argument)

      null_argument(argument).try { |found| return found }
    end
  end

  def self.given(call : Syntax::Value, checking : Checking) : Given?
    unless call.kind.call?
      named = checking.schema.try(&.node_type(call.text)) if call.kind.name?
      return Given.nodes(named.keyword) if named

      return Transforming::ValueChecker::LITERALS[call.kind]?.try { |type| Given.values([type]) }
    end

    reading(call).try(&.given(call, checking))
  end

  def self.fallbacks(call : Syntax::Value) : Array(Syntax::Value)
    reading(call).try(&.fallbacks(call)) || [] of Syntax::Value
  end

  def self.computed?(value : Syntax::Value) : Bool
    return value.args.any? { |part| reading?(part) } if value.kind.entry?
    return value.args.any? { |argument| reading?(argument) } if list(value)

    reading?(value)
  end

  def self.evaluate(value : Syntax::Value, context : Context) : Result
    return Result.new(value.to_json_any) unless value.kind.call?

    reading(value).try { |function| return function.evaluate(value, context) }
    listed(value, context)
  end

  private def self.listed(call : Syntax::Value, context : Context) : Result
    values = [] of JSON::Any
    nodes = [] of Domain::Node
    call.args.each do |argument|
      result = evaluate(argument, context)
      return result if result.error

      nodes.concat(result.nodes)
      given = result.value || next
      spread = given.as_a? if argument.kind.call?
      spread ? values.concat(spread) : values << given
    end

    Result.new(JSON::Any.new(values), nodes)
  end

  def self.key(written : Syntax::Value, context : Context) : String | Error
    key?(written, context) || NoKeyError.new(written.position, written.to_s, context.node, written.args.first.text)
  end

  def self.key?(written : Syntax::Value, context : Context) : String | Error | Nil
    result = evaluate(written, context)
    result.error.try { |error| return error }

    given = result.value || return nil

    given.as_s? || key_error(written, context.node, given)
  end

  private def self.key_error(call : Syntax::Value, node : Domain::Node, given : JSON::Any) : Error
    shown = case raw = given.raw
            when Int64, Float64 then "the number #{raw}"
            when Bool           then "the boolean #{raw}"
            when Array          then "a list"
            else                     "a hash"
            end

    KeyTypeError.new(call.position, call.to_s, shown)
  end

  def self.unbuilt(call : Syntax::Value) : NoReturn
    raise Diagnostics::NotSupportedError.new(call.position, "#{call.text}()")
  end

  def self.check_count(call : Syntax::Value, function : Function) : Nil
    arguments = function.arguments
    return if arguments.includes?(call.args.size)

    raise ArgumentCountError.new(call.position, call.text, arguments, call.args.size)
  end

  DESIGNED = {
    "select", "append", "remove", "attr", "var",
    "kebab", "snake", "camel", "pascal", "constant", "title", "sentence", "uppercase", "lowercase",
    "plural", "singular", "words", "split", "replace", "replace-all",
    "concat", "join", "first", "last", "nth", "without", "keys", "rel", "opposite",
    "content", "item", "key", "value", "move", "insert", "sort", "distinct", "without-words",
  }
end
