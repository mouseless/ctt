module Ctt::Transforming
  record RunState,
    tree : Trees::Tree,
    index : NodeIndex,
    history : History,
    requested : Hash({Trees::Node, String}, Position),
    errors : Array(Error),
    earlier : Functions::Earlier,
    config : Hash(String, JSON::Any) = {} of String => JSON::Any do
    def context(
      node : Trees::Node,
      ampersand : Trees::Node = node,
    ) : Functions::Context
      Functions::Context.new(node, ampersand, earlier, tree.root_node, index, config: config)
    end

    def context(step : Declarations::Step, node : Trees::Node) : Functions::Context
      context(node, step.rule.ampersand(node))
    end

    def placed_context(step : Declarations::Step, node : Trees::Node) : Functions::Context
      context(step, node).copy_with(place: step.declaration.place.try(&.attribute))
    end
  end
end
