require "../declarations/attribute_step"

module Ctt::Rules
  struct MapStep < Declarations::AttributeStep
    def run(node : Trees::Node, attribute : Attributes::Attribute, state : Transforming::RunState) : Nil
      found = Functions.evaluate(declaration.value, state.context(self, node))
      found.error.try { |error| return state.errors << error }

      node.attach(attribute.key, found.nodes)
      found.nodes.each { |source| state.history.record(node, self, Transforming::Action::Add, attached: source) }
    end
  end
end
