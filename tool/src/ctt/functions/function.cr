module Ctt::Functions
  abstract struct Function
    MANY = Int32::MAX

    abstract def calls : Enumerable(String)
    abstract def arguments : Range(Int32, Int32)
  end

  abstract struct ListFunction < Function
    abstract def check(
      declaration : Syntax::Declaration,
      items : Array(String)?,
      selectors : Transforming::SelectorChecker,
      nodes : Bool = false,
    ) : Nil

    abstract def apply(held : Array(JSON::Any)?, values : Array(JSON::Any)) : JSON::Any?
    abstract def verb : String
  end

  abstract struct NodeFunction < Function
    abstract def check(call : Syntax::Value, selectors : Transforming::SelectorChecker) : Nil
    abstract def nodes(call : Syntax::Value, scope : Domain::Node, ampersand : Domain::Node) : Array(Domain::Node)
  end

  alias Earlier = Hash({Domain::Node, String}, JSON::Any?)

  abstract struct ValueFunction < Function
    abstract def check(call : Syntax::Value, node_type : Domain::NodeType?, schema : Domain::Schema?) : Nil
    abstract def value(call : Syntax::Value, node : Domain::Node, earlier : Earlier) : JSON::Any?
    abstract def given(call : Syntax::Value, node_type : Domain::NodeType, schema : Domain::Schema) : Given?

    def fallbacks(call : Syntax::Value) : Array(Syntax::Value)
      [] of Syntax::Value
    end
  end

  LISTS = {
    Append::NAME => Append.new.as(ListFunction),
    Remove::NAME => Remove.new.as(ListFunction),
  }

  NODES = {
    Select::NAME => Select.new.as(NodeFunction),
    First::NAME  => First.new.as(NodeFunction),
  }

  VALUES = {
    Attr::NAME => Attr.new.as(ValueFunction),
    Keys::NAME => Keys.new.as(ValueFunction),
  }

  def self.built?(name : String) : Bool
    LISTS.has_key?(name) || NODES.has_key?(name) || VALUES.has_key?(name)
  end

  def self.[](name : String) : Function
    LISTS[name]? || NODES[name]? || VALUES[name]
  end

  def self.list(call : Syntax::Value) : ListFunction?
    function = LISTS[call.text]? || return nil
    check_count(call, function)

    function
  end

  def self.value?(call : Syntax::Value) : Bool
    call.kind.call? && VALUES.has_key?(call.text)
  end

  def self.check_value(call : Syntax::Value, node_type : Domain::NodeType?, schema : Domain::Schema?) : Nil
    function = VALUES[call.text]? || unbuilt(call)
    check_count(call, function)

    function.check(call, node_type, schema)
  end

  def self.value(value : Syntax::Value, node : Domain::Node, earlier : Earlier) : JSON::Any?
    return value.to_json_any unless value.kind.call?

    VALUES[value.text].value(value, node, earlier)
  end

  def self.key(written : Syntax::Value, node : Domain::Node, earlier : Earlier) : String?
    value(written, node, earlier).try(&.as_s?)
  end

  def self.key_error(call : Syntax::Value, node : Domain::Node, earlier : Earlier) : Error
    given = value(call, node, earlier)
    return NoKeyError.new(call.position, call.to_s, node, call.args.first.text) unless given

    shown = case raw = given.raw
            when Int64, Float64 then "the number #{raw}"
            when Bool           then "the boolean #{raw}"
            when Array          then "a list"
            else                     "a hash"
            end

    KeyTypeError.new(call.position, call.to_s, shown)
  end

  def self.given(call : Syntax::Value, node_type : Domain::NodeType, schema : Domain::Schema) : Given?
    VALUES[call.text].given(call, node_type, schema)
  end

  def self.fallbacks(call : Syntax::Value) : Array(Syntax::Value)
    VALUES[call.text].fallbacks(call)
  end

  def self.check_nodes(call : Syntax::Value, selectors : Transforming::SelectorChecker) : Nil
    function = NODES[call.text]? || unbuilt(call)
    check_count(call, function)

    function.check(call, selectors)
  end

  def self.unbuilt(call : Syntax::Value) : NoReturn
    raise Diagnostics::NotSupportedError.new(call.position, "#{call.text}()")
  end

  def self.check_count(call : Syntax::Value, function : Function) : Nil
    arguments = function.arguments
    return if arguments.includes?(call.args.size)

    raise ArgumentCountError.new(call.position, call.text, arguments, call.args.size)
  end

  def self.nodes(call : Syntax::Value, scope : Domain::Node, ampersand : Domain::Node) : Array(Domain::Node)
    NODES[call.text].nodes(call, scope, ampersand)
  end

  DESIGNED = {
    "select", "append", "remove", "attr", "var", "add",
    "kebab", "snake", "camel", "pascal", "constant", "title", "sentence", "uppercase", "lowercase",
    "plural", "singular", "words", "split", "replace", "replace-all",
    "concat", "join", "first", "last", "nth", "without", "keys", "rel", "opposite",
    "content", "item", "key", "value", "move", "insert", "sort", "distinct", "without-words",
  }
end
