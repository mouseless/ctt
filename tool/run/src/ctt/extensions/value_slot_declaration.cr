module Ctt::Extensions
  struct ValueSlotDeclaration
    def run(node : Trees::Node, attribute : Attributes::Attribute, state : Transforming::RunState) : Nil
      union = attribute.union || return
      return keep(node, state) if auto && given?(node, attribute)

      union.kind.take_slot(self, node, attribute, state)
    end

    private def own_slot?(node : Trees::Node, attribute : Attributes::Attribute) : Bool
      true
    end
  end
end
