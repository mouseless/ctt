module Ctt::Functions
  FUNCTIONS = {
    Append::NAME  => Append.new.as(Function),
    Remove::NAME  => Remove.new.as(Function),
    Select::NAME  => Select.new.as(Function),
    First::NAME   => First.new.as(Function),
    Last::NAME    => Last.new.as(Function),
    Attr::NAME    => Attr.new.as(Function),
    Keys::NAME    => Keys.new.as(Function),
    Content::NAME => Content.new.as(Function),
    Current::NAME => Current.new.as(Function),
    Scope::NAME   => Scope.new.as(Function),
    Item::NAME    => Item.new.as(Function),
    Key::NAME     => Key.new.as(Function),
    Value::NAME   => Value.new.as(Function),
    Var::NAME     => Var.new.as(Function),
  }

  DESIGNED = {
    "select", "append", "remove", "attr", "var",
    "kebab", "snake", "camel", "pascal", "constant", "title", "sentence", "uppercase", "lowercase",
    "plural", "singular", "words", "split", "replace", "replace-all",
    "concat", "join", "first", "last", "nth", "without", "keys", "rel", "opposite",
    "content", "item", "key", "value", "move", "insert", "sort", "distinct", "without-words",
    "current", "scope",
  }

  abstract struct Function; end

  abstract struct ListFunction < Function
    abstract def calls : Enumerable(String)
  end

  abstract struct ReadingFunction < Function; end

  def self.built?(name : String) : Bool
    FUNCTIONS.has_key?(name)
  end

  def self.[](name : String) : Function
    FUNCTIONS[name]
  end
end
