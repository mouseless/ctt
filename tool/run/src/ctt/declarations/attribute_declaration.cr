module Ctt::Declarations
  abstract struct AttributeDeclaration
    def run(node : Trees::Node, state : Transforming::RunState) : Nil
      attribute = node.node_type.attribute_named(name) || return
      return unless own_slot?(node, attribute)
      return keep(node, state) if default? && given?(node, attribute)

      run(node, attribute, state)
    end

    def given?(node : Trees::Node, attribute : Attributes::Attribute) : Bool
      node.has_attribute?(name) || !node.slot(attribute.key).nil?
    end

    private def own_slot?(node : Trees::Node, attribute : Attributes::Attribute) : Bool
      held = slot || return true

      attribute.union.try(&.kind.holds_slot?(node, attribute, held)) != false
    end

    abstract def run(node : Trees::Node, attribute : Attributes::Attribute, state : Transforming::RunState) : Nil
  end
end
