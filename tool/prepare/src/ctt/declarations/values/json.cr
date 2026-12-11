module Ctt::Declarations::Values
  struct Json < Value
    def check_literal(
      declaration : Syntax::Declaration, types : Attributes::Taken,
      call : Value? = nil,
      named : Bool = false,
      keyed : String? = nil,
    ) : Nil
      super if args.empty? || Attributes::DataType.flat(Attributes::DataType.data(types)).none?(&.json?)
    end

    def check_call(checking : Functions::Checking) : Nil
      call = args.first? || return
      Functions.check(call, checking)
      shown = "#{Syntax::Value::WORD_JSON}()"
      node = call.given(checking).try(&.node_or_warn(call, shown, checking.selectors)) || return

      raise Attributes::JsonNodeError.new(call.position, node.naming.article)
    end
  end
end
