module Ctt::Functions
  struct Scope
    def check(call : Declarations::Value, checking : Checking) : Nil
      call.args.first?.try { |value| Functions.check(value, at_scope(checking)) }
    end

    def given(call : Declarations::Value, checking : Checking) : Given?
      at = at_scope(checking)
      value = call.args.first? || return Given.nodes(at.node_type.try(&.keyword) || Given::NODE)

      value.given(at)
    end

    def arguments : Range(Int32, Int32)
      0..1
    end

    private def at_scope(checking : Checking) : Checking
      scope = checking.selecting ? checking.current : checking.schema.root

      checking.copy_with(node_type: scope, testing: false, selecting: false)
    end
  end
end
