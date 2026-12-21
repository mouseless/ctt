module Ctt::Functions
  struct Ending
    alias Place = {Trees::Node, Int32, Int32, Int32}

    def reach(context : Context, values : Array(Trees::Value), nodes : Array(Trees::Node)) : Nil
      if key || every?
        owners(context).each do |node|
          id = id_at(node)
          each_pair(node, id) { |_, value| values << value }
          each_keyed_node(node, id) { |found| nodes << found }
        end
        nodes.concat(search(@selector, context)) if loose? || every?
      elsif name = attribute
        owners(context).each { |node| read(node, name, values, nodes) }
      else
        nodes.concat(search(@selector, context))
      end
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
        unless held && held.holds_values?
          next related(owner, name).each { |node| yield Trees::Attachment.new(node), place(node) }
        end

        if held.holds_value_hash? && (id = kept_key)
          next if each_indexed(owner, held.key, id) { |attachment, place| yield attachment, place }
        end

        picked = picked(owner, held.key)
        each_placed(owner, held.key) do |item, at, place|
          yield item.attached_as(owner, held.key, at), place if picked.includes?(at)
        end
      end
    end

    def reach_entries(context : Context, pairs : Array(Entry), nodes : Array(Trees::Node)) : Nil
      owners(context).each do |node|
        id = id_at(node)
        each_pair(node, id) { |key, value| pairs << {key, value} }
        each_keyed_node(node, id) { |found| nodes << found }
      end

      nodes.concat(search(@selector, context)) if loose? || every?
    end

    def each_entry(
      node : Trees::Node, id : Selectors::IdSelector? = id_at(node), & : Trees::Attachment, Place ->
    ) : Nil
      each_hash(node) do |attribute|
        each_scanned(node, attribute.key, id) { |attachment, place| yield attachment, place }
      end
    end

    private def each_pair(node : Trees::Node, id : Selectors::IdSelector?, & : String, Trees::Value ->) : Nil
      each_hash(node) do |attribute|
        held = keyed(node, attribute.key) if id && id.exact?
        next held[id.name]?.try { |value| yield id.name, value } if held && id

        each_scanned(node, attribute.key, id) do |attachment|
          attachment.entry.try { |key, value| yield key, value }
        end
      end
    end

    private def keyed(owner : Trees::Node, attribute_key : String) : Hash(String, Trees::Value)?
      owner.values[attribute_key]?.as?(Trees::Items).try(&.value(true).as_h?)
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
      first = owner.compounds.first? || return [context.node]
      stepped = owner.compounds.size > 1 || first.combinator.is_a?(Syntax::Child)
      return [context.node] unless stepped || !first.simple_selectors.empty?

      search(owner, context)
    end

    private def read(owner : Trees::Node, name : String, values : Array(Trees::Value), nodes : Array(Trees::Node)) : Nil
      attribute = owner.node_type.attribute_named(name)
      return nodes.concat(related(owner, name)) unless attribute && attribute.holds_values?

      given = owner.attribute_value(name) || return
      if attribute.holds_value_hash? && (id = kept_key)
        indexed(owner, attribute.key, id).try do |items, found|
          return found.each { |at| items.all[at].as?(Trees::Entry).try { |entry| values << entry.value } }
        end
      end

      held = given.items || [given]
      picked = picked(owner, attribute.key)

      values.concat((0...held.size).select { |at| picked.includes?(at) }.map { |at| held[at] })
    end

    private def picked(owner : Trees::Node, attribute_key : String) : Set(Int32)
      items = owner.held(attribute_key).map_with_index { |item, at| item.attached_as(owner, attribute_key, at) }

      Syntax::ContentPlace.new(attribute.not_nil!, kept: kept).picked(items)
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
