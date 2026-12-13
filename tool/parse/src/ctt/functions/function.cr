module Ctt::Functions
  FUNCTIONS = {

    Append::NAME       => Append.new.as(Function),
    Article::NAME      => Article.new.as(Function),
    AsBoolean::NAME    => AsBoolean.new.as(Function),
    AsEnum::NAME       => AsEnum.new.as(Function),
    AsNumber::NAME     => AsNumber.new.as(Function),
    AsString::NAME     => AsString.new.as(Function),
    Attr::NAME         => Attr.new.as(Function),
    Camel::NAME        => Camel.new.as(Function),
    Concat::NAME       => Concat.new.as(Function),
    Constant::NAME     => Constant.new.as(Function),
    Content::NAME      => Content.new.as(Function),
    Current::NAME      => Current.new.as(Function),
    Distinct::NAME     => Distinct.new.as(Function),
    First::NAME        => First.new.as(Function),
    Insert::NAME       => Insert.new.as(Function),
    Item::NAME         => Item.new.as(Function),
    Join::NAME         => Join.new.as(Function),
    Kebab::NAME        => Kebab.new.as(Function),
    Key::NAME          => Key.new.as(Function),
    Keys::NAME         => Keys.new.as(Function),
    Last::NAME         => Last.new.as(Function),
    Lower::NAME        => Lower.new.as(Function),
    Move::NAME         => Move.new.as(Function),
    Nth::NAME          => Nth.new.as(Function),
    Pascal::NAME       => Pascal.new.as(Function),
    Plural::NAME       => Plural.new.as(Function),
    RangeOf::NAME      => RangeOf.new.as(Function),
    Remove::NAME       => Remove.new.as(Function),
    Replace::NAME      => Replace.new.as(Function),
    ReplaceAll::NAME   => ReplaceAll.new.as(Function),
    Scope::NAME        => Scope.new.as(Function),
    Select::NAME       => Select.new.as(Function),
    Sentence::NAME     => Sentence.new.as(Function),
    Singular::NAME     => Singular.new.as(Function),
    Snake::NAME        => Snake.new.as(Function),
    Sort::NAME         => Sort.new.as(Function),
    SourceVar::NAME    => SourceVar.new.as(Function),
    Split::NAME        => Split.new.as(Function),
    Title::NAME        => Title.new.as(Function),
    ToSorted::NAME     => ToSorted.new.as(Function),
    Upper::NAME        => Upper.new.as(Function),
    Value::NAME        => Value.new.as(Function),
    Var::NAME          => Var.new.as(Function),
    With::NAME         => With.new.as(Function),
    Without::NAME      => Without.new.as(Function),
    WithoutWords::NAME => WithoutWords.new.as(Function),
    Words::NAME        => Words.new.as(Function),
  }

  DESIGNED = {
    "select", "append", "remove", "attr", "var", "json", "string", "number", "boolean", "article",
    "kebab", "snake", "camel", "pascal", "constant", "title", "sentence", "upper", "lower",
    "plural", "singular", "words", "split", "replace", "replace-all",
    "concat", "join", "first", "last", "nth", "range", "without", "keys",
    "content", "item", "key", "value", "move", "insert", "with", "sort", "to-sorted", "distinct", "without-words",
    "current", "scope", "source-var",
  }

  EDITING = {"append", "insert", "move", "remove", "sort"}

  abstract struct Function
    def argument(at : Int32) : Argument
      Argument::PLAIN
    end

    def added_from : Int32
      0
    end

    def mappable? : Bool
      true
    end
  end

  abstract struct ListFunction < Function
    abstract def calls : Enumerable(String)
  end

  abstract struct ReadingFunction < Function; end

  def self.added(call : Syntax::Value) : Array(Syntax::Value)
    call.args[(FUNCTIONS[call.text]?.try(&.added_from) || 0)..]
  end

  def self.built?(name : String) : Bool
    FUNCTIONS.has_key?(name)
  end

  def self.[](name : String) : Function
    FUNCTIONS[name]
  end
end
