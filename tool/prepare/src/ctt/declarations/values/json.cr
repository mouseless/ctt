module Ctt::Declarations::Values
  struct Json < Value
    def check_literal(declaration : Syntax::Declaration, types : Array(String)) : Nil
      super if args.empty? || !types.includes?(Schemas::Schema::TYPE_JSON)
    end

    def check_call(checking : Functions::Checking) : Nil
      call = args.first? || return
      Functions.check(call, checking)
      node = call.given(checking).try(&.node) || return

      raise Attributes::JsonNodeError.new(call.position, node.naming.article)
    end
  end
end
