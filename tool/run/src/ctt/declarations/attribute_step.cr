module Ctt::Declarations
  abstract struct AttributeStep
    def run(node : Trees::Node, state : Transforming::RunState) : Nil
      attribute = node.node_type.attribute_named(name) || return

      run(node, attribute, state)
    end

    abstract def run(node : Trees::Node, attribute : Attributes::Attribute, state : Transforming::RunState) : Nil
  end
end
