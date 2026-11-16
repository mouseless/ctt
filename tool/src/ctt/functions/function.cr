module Ctt::Functions
  # A function of the language, a file each: the parser asks which
  # calls its arguments may be. A list function works on a list's values,
  # and a node function gives nodes.
  abstract struct Function
    # The calls its arguments may be; any other stands alone.
    abstract def calls : Enumerable(String)
  end

  # A function of values: the compiler checks a declaration calling it, and
  # the run applies it to the list a node holds.
  abstract struct ListFunction < Function
    # Checks a declaration calling it, `items` the types of the list it's
    # given to, nil when its attribute isn't a list; `nodes` when the list
    # holds nodes, child nodes or refs, `items` naming their node type.
    abstract def check(
      declaration : Syntax::Declaration,
      items : Array(String)?,
      selectors : Transforming::SelectorChecker,
      nodes : Bool = false,
    ) : Nil

    # What a list holding `held` becomes, given `values`; nil leaves it as
    # it is.
    abstract def apply(held : Array(JSON::Any)?, values : Array(JSON::Any)) : JSON::Any?

    # How inspect names what it did.
    abstract def verb : String
  end

  # A function giving nodes, what a ref takes: the compiler checks its call,
  # and the run asks it for nodes from the rule's node.
  abstract struct NodeFunction < Function
    abstract def check(call : Syntax::Value, selectors : Transforming::SelectorChecker) : Nil

    # `ampersand`: the node `&` stands for, the parent rule's in a nested rule.
    abstract def nodes(call : Syntax::Value, scope : Domain::Node, ampersand : Domain::Node) : Array(Domain::Node)
  end

  # The functions built so far, by name; a call to any other one designed
  # isn't supported yet.
  LISTS = {
    Append::NAME => Append.new.as(ListFunction),
    Remove::NAME => Remove.new.as(ListFunction),
  }
  NODES = {
    Select::NAME => Select.new.as(NodeFunction),
    First::NAME  => First.new.as(NodeFunction),
  }

  def self.built?(name : String) : Bool
    LISTS.has_key?(name) || NODES.has_key?(name)
  end

  # A built function, by name.
  def self.[](name : String) : Function
    LISTS[name]? || NODES[name]
  end

  # A call giving nodes, checked by its function; a call to any other
  # function there isn't built yet.
  def self.check_nodes(call : Syntax::Value, selectors : Transforming::SelectorChecker) : Nil
    function = NODES[call.text]? || raise Diagnostics::NotSupportedError.new(call.position, "#{call.text}()")

    function.check(call, selectors)
  end

  # The nodes a call gives from `scope`.
  def self.nodes(call : Syntax::Value, scope : Domain::Node, ampersand : Domain::Node = scope) : Array(Domain::Node)
    NODES[call.text].nodes(call, scope, ampersand)
  end

  # Every function the language designs, built or not: a call to another
  # is an unknown name.
  DESIGNED = {
    "select", "append", "remove", "attr", "part", "var", "add", "from-keys",
    "kebab", "snake", "camel", "pascal", "constant", "title", "sentence", "uppercase", "lowercase",
    "plural", "singular", "words", "split", "replace", "replace-all",
    "concat", "join", "first", "last", "nth", "without", "rel", "opposite",
  }
end
