module Ctt::Transforming
  record RunState,
    tree : Trees::Tree,
    index : NodeIndex,
    history : History,
    requested : Hash({Trees::Node, String}, Position),
    errors : Array(Error),
    earlier : Functions::Earlier,
    config : Hash(String, JSON::Any) = {} of String => JSON::Any,
    read_root : Trees::Node? = nil,
    read_index : NodeIndex? = nil do
    def context(
      node : Trees::Node,
      ampersand : Trees::Node = node,
    ) : Functions::Context
      Functions::Context.new(
        read(node),
        read(ampersand),
        earlier,
        read_root || tree.root_node,
        read_index || index,
        config: config,
      )
    end

    private def read(node : Trees::Node) : Trees::Node
      read_root.try { |root| node.attached_source || root } || node
    end

    def context(step : Declarations::Step, node : Trees::Node) : Functions::Context
      context(node, step.rule.ampersand(node))
    end

    def placed_context(step : Declarations::Step, node : Trees::Node) : Functions::Context
      context(step, node).copy_with(place: step.declaration.place.try(&.attribute))
    end
  end
end
