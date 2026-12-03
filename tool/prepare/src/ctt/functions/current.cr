module Ctt::Functions
  struct Current
    def check(call : Declarations::Value, checking : Checking) : Nil
      call.args.first?.try { |value| Functions.check(value, at_rule(checking)) }
    end

    def given(call : Declarations::Value, checking : Checking) : Given?
      at = at_rule(checking)
      value = call.args.first? || return Given.nodes(at.node_type.try(&.keyword) || Given::NODE)

      value.given(at)
    end

    def arguments : Range(Int32, Int32)
      0..1
    end

    private def at_rule(checking : Checking) : Checking
      checking.copy_with(node_type: checking.testing ? checking.current : checking.node_type, testing: false)
    end
  end
end
