module Ctt::Functions
  struct Ending
    alias Place = {Trees::Node, Int32, Int32, Int32}

    def bound(context : Context) : Ending
      computed? ? Ending.new(@selector.bound(context)) : self
    end

    def computed? : Bool
      @selector.computed?
    end

    def rooted? : Bool
      @selector.compounds.first.root?
    end

    def each_attachment(context : Context, & : Trees::Attachment, Place ->) : Nil
      if key || every?
        owners(context).each do |owner|
          id = id_at(owner)
          each_entry(owner, id) { |entry, place| yield entry, place }
          each_keyed_node(owner, id) { |found| yield Trees::Attachment.new(found), place(found) }
        end
        return unless loose? || every?

        return search(@selector, context).each { |node| yield Trees::Attachment.new(node), place(node) }
      end

      name = attribute
      return search(@selector, context).each { |node| yield Trees::Attachment.new(node), place(node) } unless name

      owners(context).each do |owner|
        held = owner.node_type.attribute_named(name)
        unless held && held.holds_values? && !owner.held_child(held.key)
          next related(owner, name).each { |node| yield Trees::Attachment.new(node), place(node) }
        end

        if held.holds_value_hash? && (id = kept_key)
          next if each_indexed(owner, held.key, id) { |attachment, place| yield attachment, place }
        end

        picked = picked(owner, held.key) if kept
        each_placed(owner, held.key) do |item, at, place|
          yield item.attached_as(owner, held.key, at), place if picked.nil? || picked.includes?(at)
        end
      end
    end

    def each_entry(
      node : Trees::Node, id : Selectors::IdSelector? = id_at(node), & : Trees::Attachment, Place ->
    ) : Nil
      each_hash(node) do |attribute|
        each_scanned(node, attribute.key, id) { |attachment, place| yield attachment, place }
      end
    end

    private def each_scanned(
      owner : Trees::Node, attribute_key : String, id : Selectors::IdSelector?, & : Trees::Attachment, Place ->
    ) : Nil
      return if id && !every? && each_indexed(owner, attribute_key, id) { |attachment, place| yield attachment, place }

      each_placed(owner, attribute_key) do |item, at, place|
        attachment = item.attached_as(owner, attribute_key, at)
        found = attachment.entry.try(&.first) || next
        yield attachment, place if every? || id.try(&.key?(found))
      end
    end

    private def each_indexed(
      owner : Trees::Node, attribute_key : String, id : Selectors::IdSelector, & : Trees::Attachment, Place ->
    ) : Bool
      items, found = indexed(owner, attribute_key, id) || return false
      slot = slot(owner, attribute_key)
      found.each { |at| yield items.all[at].attached_as(owner, attribute_key, at), {owner, 1, slot, at} }

      true
    end

    private def indexed(
      owner : Trees::Node, attribute_key : String, id : Selectors::IdSelector,
    ) : {Trees::Items, Array(Int32)}?
      items = owner.values[attribute_key]?.as?(Trees::Items) || return nil
      return nil unless items.nodes.empty?

      {items, id.exact? ? items.keyed_at(id.name) : items.keyed_at(id.id)}
    end

    private def kept_key : Selectors::IdSelector?
      part = @selector.compounds.last.pseudo_node || return nil
      return nil unless part.simple_selectors.size == 1

      part.simple_selectors.first.as?(Selectors::IdSelector)
    end

    private def slot(owner : Trees::Node, attribute_key : String) : Int32
      owner.values.each_with_index { |(held, _), at| return at if held == attribute_key }

      0
    end

    private def each_placed(owner : Trees::Node, attribute_key : String, & : Trees::Item, Int32, Place ->) : Nil
      slot = slot(owner, attribute_key)
      before = owner
      owner.held(attribute_key).each_with_index do |item, at|
        if node = item.as?(Trees::Node)
          yield item, at, place(node)
          before = node
          while last = before.children.last?
            before = last
          end
        else
          yield item, at, {before, 1, slot, at}
        end
      end
    end

    private def place(node : Trees::Node) : Place
      {node, 0, 0, 0}
    end

    private def id_at(node : Trees::Node) : Selectors::IdSelector?
      key.try(&.at(node)).as?(Selectors::IdSelector)
    end

    private def each_keyed_node(node : Trees::Node, id : Selectors::IdSelector?, & : Trees::Node ->) : Nil
      keyed = id || return
      each_named(node) do |attribute|
        next unless attribute.holds_nodes?

        node.items(attribute.key).each { |found| yield found if keyed.key?(found.id.text) }
      end
    end

    private def each_hash(node : Trees::Node, & : Attributes::Attribute ->) : Nil
      each_named(node) { |attribute| yield attribute if attribute.holds_value_hash? }
    end

    private def each_named(node : Trees::Node, & : Attributes::Attribute ->) : Nil
      node_type = node.node_type
      name = hash_name
      return node_type.attributes.each_value { |attribute| yield attribute } unless name

      node_type.attribute_named(name).try { |attribute| yield attribute }
    end

    private def owners(context : Context) : Array(Trees::Node)
      first = owner.compounds.first? || return context.node.alone
      stepped = owner.compounds.size > 1 || first.combinator.is_a?(Syntax::Child)
      return context.node.alone unless stepped || !first.simple_selectors.empty?

      search(owner, context)
    end

    private def picked(owner : Trees::Node, attribute_key : String) : Set(Int32)
      Syntax::ContentPlace.new(attribute.not_nil!, kept: kept).picked(owner.held_attachments(attribute_key))
    end

    private def related(owner : Trees::Node, name : String) : Array(Trees::Node)
      found = owner.related(name)
      part = @selector.compounds.last.pseudo_node || return found
      tested = part.simple_selectors.reject(Selectors::PositionSelector)
      kept = kept(found.size).map { |at| found[at] }
      return kept if tested.empty?

      compound = Syntax::Compound.new(tested, part.position)
      kept.select { |node| compound.matches?(node) }
    end

    private def kept(size : Int32) : Array(Int32)
      part = @selector.compounds.last.pseudo_node
      return (0...size).to_a unless part

      Selectors::PositionSelector.kept(part.simple_selectors, size)
    end

    private def search(selector : Syntax::Selector, context : Context) : Array(Trees::Node)
      Selectors::Search.new(context.index, context.root).from(selector, context.node, context.ampersand)
    end
  end
end
