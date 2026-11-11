require "./function"

module Bake::Functions
  # `exclude("Sale")`: takes its values out of a list; a node lacking the
  # list keeps lacking it. Its values may be `select()` or `var()`.
  struct Exclude < ListFunction
    NAME = "exclude"

    def calls : Enumerable(String)
      {"select", "var"}
    end

    # Only on a list, each value of its items' type; a bare name is text
    # left unquoted.
    def check(declaration : Syntax::Declaration, items : Array(String)?) : Nil
      call = declaration.value
      items || raise ExcludeOnSingleError.new(call.position, declaration.property)
      call.args.each do |argument|
        raise Baking::UnquotedTextError.new(argument.position, argument.text) if argument.kind.name?

        Baking::ValueChecker.check(declaration, argument, items)
      end
    end

    def apply(held : Array(JSON::Any)?, values : Array(JSON::Any)) : JSON::Any?
      held.try { |list| JSON::Any.new(list - values) }
    end

    def verb : String
      Output::Explainer::REMOVED
    end
  end
end
