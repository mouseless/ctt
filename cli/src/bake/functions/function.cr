module Bake::Functions
  # A function of the standard library, a file each: the parser asks which
  # calls its arguments may be, the compiler checks a declaration calling
  # it, and the run applies it.
  abstract struct Function
    # The calls its arguments may be; any other stands alone.
    abstract def calls : Enumerable(String)

    # Checks a declaration calling it, `items` the types of the list it's
    # given to, nil when its attribute isn't a list.
    abstract def check(declaration : Syntax::Declaration, items : Array(String)?) : Nil

    # What a list holding `held` becomes, given `values`; nil leaves it as
    # it is.
    abstract def apply(held : Array(JSON::Any)?, values : Array(JSON::Any)) : JSON::Any?

    # How inspect names what it did.
    abstract def verb : String
  end

  # The functions built so far, by name; a call to any other one designed
  # isn't supported yet.
  BUILT = {Exclude::NAME => Exclude.new.as(Function)}

  # Every function the language designs, built or not: a call to another
  # is an unknown name.
  DESIGNED = {
    "select", "exclude", "attr", "part", "var", "add", "from-keys",
    "kebab", "snake", "camel", "pascal", "constant", "title", "sentence", "uppercase", "lowercase",
    "plural", "singular", "words", "split", "replace", "replace-all",
    "concat", "join", "first", "last", "nth", "without", "rel", "opposite",
  }
end
