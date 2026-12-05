module Ctt::Declarations
  abstract struct AttributeDeclaration
    def run(node : Trees::Node, state : Transforming::RunState) : Nil
      attribute = node.node_type.attribute_named(name) || return
      return keep(node, state) if default? && given?(node, attribute)

      run(node, attribute, state)
    end

    def given?(node : Trees::Node, attribute : Attributes::Attribute) : Bool
      !node.attribute_value(name).nil?
    end

    abstract def run(node : Trees::Node, attribute : Attributes::Attribute, state : Transforming::RunState) : Nil
  end
end
