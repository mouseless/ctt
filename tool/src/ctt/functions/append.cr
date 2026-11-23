require "./function"

module Ctt::Functions
  struct Append < ListFunction
    NAME = "append"

    def arguments : Range(Int32, Int32)
      1..MANY
    end

    def calls : Enumerable(String)
      {"var"}
    end

    def check(
      declaration : Syntax::Declaration,
      items : Array(String)?,
      selectors : Transforming::SelectorChecker,
      nodes : Bool = false,
    ) : Nil
      call = declaration.value
      items || raise AppendOnSingleError.new(call.position, declaration.property)
      call.args.each do |argument|
        Transforming::ValueChecker.quoted(argument)

        Transforming::ValueChecker.check(declaration, argument, items)
      end
    end

    def apply(held : Array(JSON::Any)?, values : Array(JSON::Any)) : JSON::Any?
      JSON::Any.new((held || [] of JSON::Any) + values)
    end

    def verb : String
      Output::Explainer::VERB_ADDED
    end
  end
end
