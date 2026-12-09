module Ctt::Functions
  struct Ending
    def reach(context : Context, values : Array(Trees::Value), nodes : Array(Trees::Node)) : Nil
      if key || every?
        owners(context).each { |node| each_entry(node) { |entry| values << entry.value.not_nil! } }
        nodes.concat(search(@selector, context)) if loose? || every?
      elsif name = attribute
        owners(context).each { |node| read(node, name, values, nodes) }
      else
        nodes.concat(search(@selector, context))
      end
    end

    def each_attachment(context : Context, & : Trees::Attachment ->) : Nil
      if key || every?
        owners(context).each do |owner|
          each_entry(owner) { |entry| yield entry }
        end
        return unless loose? || every?

        return search(@selector, context).each { |node| yield Trees::Attachment.new(node) }
      end

      name = attribute
      return search(@selector, context).each { |node| yield Trees::Attachment.new(node) } unless name

      owners(context).each do |owner|
        held = owner.node_type.attribute_named(name)
        next related(owner, name).each { |node| yield Trees::Attachment.new(node) } unless held && held.holds_values?

        given = owner.attribute_value(name) || next
        if held.holds_json?
          yield Trees::Attachment.new(owner, held.key, given) if kept(1).any?
        elsif hash = given.as_h?
          pairs = hash.to_a
          kept(pairs.size).each { |at| yield Trees::Attachment.new(owner, held.key, pairs[at][1], key: pairs[at][0]) }
        elsif list = given.as_a?
          kept(list.size).each { |at| yield Trees::Attachment.new(owner, held.key, list[at], index: at) }
        elsif kept(1).any?
          yield Trees::Attachment.new(owner, held.key, given)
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

    def each_entry(node : Trees::Node, & : Trees::Attachment ->) : Nil
      each_hash(node) do |attribute, id|
        attribute_key = attribute.key
        pairs = node.values[attribute_key]?.as?(Trees::Items).try(&.all.compact_map { |item| entry_pair(item) })
        pairs ||= node[attribute_key]?.try(&.as_h?).try(&.to_a) || [] of Entry
        pairs.each do |found, value|
          yield Trees::Attachment.new(node, attribute_key, value, key: found) if every? || id.try(&.key?(found))
        end
      end
    end

    private def each_keyed_node(node : Trees::Node, & : Trees::Node ->) : Nil
      each_hash(node) do |attribute, id|
        next unless attribute.holds_nodes? && id

        node.items(attribute.key).each { |found| yield found if id.key?(found.id.text) }
      end
    end

    private def each_hash(node : Trees::Node, & : Attributes::Attribute, Selectors::IdSelector? ->) : Nil
      node_type = node.node_type
      attributes = hash_name.try { |name| [node_type.attribute_named(name)].compact } || node_type.attributes.values
      attributes.each do |attribute|
        next unless attribute.collection.hash? && attribute.holds_values?

        yield attribute, key.try(&.at(node)).as?(Selectors::IdSelector)
      end
    end

    private def entry_pair(item : Trees::Item) : Entry?
      entry = item.as?(Trees::Entry) || return nil
      key = entry.key || return nil

      {key, entry.value}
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
      held = (given.items unless attribute.holds_json?) || [given]

      values.concat(kept(held.size).map { |at| held[at] })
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
