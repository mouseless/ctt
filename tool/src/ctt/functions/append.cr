require "./function"

module Ctt::Functions
  # `append("Sale")`: adds its values at the end of a list, keeping what's
  # there, a value it holds too, as a list isn't a set; a node lacking the
  # list gets one. Its values may be `var()`.
  struct Append < ListFunction
    NAME = "append"

    def calls : Enumerable(String)
      {"var"}
    end

    # Only on a list, each value of its items' type; a bare name is text
    # left unquoted.
    def check(
      declaration : Syntax::Declaration,
      items : Array(String)?,
      selectors : Transforming::SelectorChecker,
      nodes : Bool = false,
    ) : Nil
      call = declaration.value
      items || raise AppendOnSingleError.new(call.position, declaration.property)
      call.args.each do |argument|
        raise Transforming::UnquotedTextError.new(argument.position, argument.text) if argument.kind.name?

        Transforming::ValueChecker.check(declaration, argument, items)
      end
    end

    def apply(held : Array(JSON::Any)?, values : Array(JSON::Any)) : JSON::Any?
      JSON::Any.new((held || [] of JSON::Any) + values)
    end

    def verb : String
      Output::Explainer::ADDED
    end
  end
end
