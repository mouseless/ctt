module Ctt::Transforming
  record RunState,
    tree : Trees::Tree,
    index : NodeIndex,
    history : History,
    requests : Requests,
    errors : Array(Error),
    earlier : Functions::Earlier,
    config : Hash(String, Trees::Value) = {} of String => Trees::Value,
    read_root : Trees::Node? = nil,
    read_index : NodeIndex? = nil,
    missing : Functions::MissingItems = Functions::MissingItems.new do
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
        sourceless: !read_root.nil? && node.attachment.nil?,
        holder: (node if read_root),
        on_value: !read_root.nil? && !node.attachment.try(&.value).nil?,
        missing: missing,
      )
    end

    private def read(node : Trees::Node) : Trees::Node
      read_root.try { |root| node.attachment.try(&.anchor) || root } || node
    end

    def context(declaration : Declarations::Declaration, node : Trees::Node) : Functions::Context
      loaded = !read_root.nil? && node.attachment.nil? && !declaration.is_a?(Rules::MapDeclaration)

      rank = tree.building_rank if read_root

      property = declaration.syntax.property
      listing = node.node_type.attribute_named(property).try(&.enum_type)

      ampersand = declaration.rule.ampersand(node, context(node))

      context(node, ampersand).copy_with(loaded: loaded, rank: rank, listing: listing, listed: property)
    end

    def placed_context(declaration : Declarations::Declaration, node : Trees::Node) : Functions::Context
      context(declaration, node).copy_with(place: declaration.syntax.place.try(&.attribute))
    end
  end
end
