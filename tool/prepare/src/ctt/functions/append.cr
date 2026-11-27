module Ctt::Functions
  struct Append
    def check(
      declaration : Syntax::Declaration, call : Declarations::Value, items : Array(String)?, checking : Checking,
      nodes : Bool = false,
    ) : Nil
      items || raise AppendOnSingleError.new(call.position, declaration.property)
      call.args.each do |argument|
        argument.check_quoted

        argument.check_literal(declaration, items)
      end
    end

    def arguments : Range(Int32, Int32)
      1..MANY
    end
  end
end
