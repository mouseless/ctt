require "./function"

module Ctt::Functions
  struct Remove < ListFunction
    NAME = "remove"

    def arguments : Range(Int32, Int32)
      1..MANY
    end

    def calls : Enumerable(String)
      {"select", "var"}
    end

    def check(
      declaration : Syntax::Declaration,
      items : Array(String)?,
      checking : Checking,
      nodes : Bool = false,
    ) : Nil
      call = declaration.value
      items || raise RemoveOnSingleError.new(call.position, declaration.property)
      call.args.each do |argument|
        Transforming::ValueChecker.quoted(argument)
        next Transforming::ValueChecker.check(declaration, argument, items) unless argument.kind.call?

        Functions.check(argument, checking)
        given = Functions.given(argument, checking) || next

        Transforming::Takes.check_items(declaration, argument, given, items, nodes)
      end
    end

    def apply(held : Array(JSON::Any)?, values : Array(JSON::Any)) : JSON::Any?
      held.try { |list| JSON::Any.new(list - values) }
    end

    def change : Transforming::Change
      Transforming::Change::Remove
    end
  end
end
