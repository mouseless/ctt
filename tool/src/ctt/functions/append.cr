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
      call : Declarations::Value,
      items : Array(String)?,
      checking : Checking,
      nodes : Bool = false,
    ) : Nil
      items || raise AppendOnSingleError.new(call.position, declaration.property)
      call.args.each do |argument|
        argument.check_quoted

        argument.check_literal(declaration, items)
      end
    end

    def apply(held : Array(JSON::Any)?, values : Array(JSON::Any)) : JSON::Any?
      JSON::Any.new((held || [] of JSON::Any) + values)
    end

    def action : Transforming::Action
      Transforming::Action::Add
    end
  end
end
