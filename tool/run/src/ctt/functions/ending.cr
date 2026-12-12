module Ctt::Functions
  struct Ending
    alias Place = {Int32, Int32, Int32, Int32}

    def reach(context : Context, values : Array(Trees::Value), nodes : Array(Trees::Node)) : Nil
      if key || every?
        owners(context).each do |node|
          each_entry(node) { |entry| values << entry.value.not_nil! }
          each_keyed_node(node) { |found| nodes << found }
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
          each_entry(owner) { |entry, place| yield entry, place }
          each_keyed_node(owner) { |found| yield Trees::Attachment.new(found), place(found) }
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

        picked = picked(owner, held.key)
        each_placed(owner, held.key) do |item, at, place|
          yield item.attached_as(owner, held.key, at), place if picked.includes?(at)
        end
      end
    end

    def reach_entries(context : Context, pairs : Array(Entry), nodes : Array(Trees::Node)) : Nil
      owners(context).each do |node|
        each_entry(node) { |entry| pairs << {entry.key.not_nil!, entry.value.not_nil!} }
        each_keyed_node(node) { |found| nodes << found }
      end

      nodes.concat(search(@selector, context)) if loose? || every?
    end

    def each_entry(node : Trees::Node, & : Trees::Attachment, Place ->) : Nil
      each_hash(node) do |attribute, id|
        each_placed(node, attribute.key) do |item, at, place|
          attachment = item.attached_as(node, attribute.key, at)
          found = attachment.entry.try(&.first) || next
          yield attachment, place if every? || id.try(&.key?(found))
        end
      end
    end

    private def each_placed(owner : Trees::Node, attribute_key : String, & : Trees::Item, Int32, Place ->) : Nil
      slot = owner.values.keys.index(attribute_key) || 0
      before = owner
      owner.held(attribute_key).each_with_index do |item, at|
        if node = item.as?(Trees::Node)
          yield item, at, place(node)
          before = node
          while last = before.children.last?
            before = last
          end
        else
          yield item, at, {before.index, 1, slot, at}
        end
      end
    end

    private def place(node : Trees::Node) : Place
      {node.index, 0, 0, 0}
    end

    private def each_keyed_node(node : Trees::Node, & : Trees::Node ->) : Nil
      id = key.try(&.at(node)).as?(Selectors::IdSelector) || return
      named(node).each do |attribute|
        next unless attribute.holds_nodes?

        node.items(attribute.key).each { |found| yield found if id.key?(found.id.text) }
      end
    end

    private def each_hash(node : Trees::Node, & : Attributes::Attribute, Selectors::IdSelector? ->) : Nil
      named(node).each do |attribute|
        next unless attribute.holds_value_hash?

        yield attribute, key.try(&.at(node)).as?(Selectors::IdSelector)
      end
    end

    private def named(node : Trees::Node) : Array(Attributes::Attribute)
      node_type = node.node_type

      hash_name.try { |name| [node_type.attribute_named(name)].compact } || node_type.attributes.values
    end

    private def owners(context : Context) : Array(Trees::Node)
      first = owner.compounds.first?
      return [context.node] unless first && (owner.compounds.size > 1 || !first.simple_selectors.empty?)

      search(owner, context)
    end

    private def read(owner : Trees::Node, name : String, values : Array(Trees::Value), nodes : Array(Trees::Node)) : Nil
      attribute = owner.node_type.attribute_named(name)
      return nodes.concat(related(owner, name)) unless attribute && attribute.holds_values?

      given = owner.attribute_value(name) || return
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
