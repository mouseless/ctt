module Ctt::Transforming
  record RunState,
    tree : Trees::Tree,
    index : NodeIndex,
    history : History,
    requests : Requests,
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
        entry: (node.attachment.try(&.entry) if read_root),
        held: (node.attachment.try(&.value) if read_root),
        config: config,
        sourceless: sourceless?(node),
        holder: (node if read_root),
      )
    end

    private def sourceless?(node : Trees::Node) : Bool
      !read_root.nil? && (node.attachment.nil? || !node.attachment.try(&.value).nil?)
    end

    private def read(node : Trees::Node) : Trees::Node
      read_root.try { |root| node.attachment.try { |attachment| attachment.anchor unless attachment.value } || root } || node
    end

    def context(step : Declarations::Step, node : Trees::Node) : Functions::Context
      loaded = !read_root.nil? && node.attachment.nil? && !step.is_a?(Rules::MapStep)

      context(node, step.rule.ampersand(node)).copy_with(loaded: loaded)
    end

    def placed_context(step : Declarations::Step, node : Trees::Node) : Functions::Context
      context(step, node).copy_with(place: step.declaration.place.try(&.attribute))
    end
  end
end
