module Ctt::Functions
  struct Ending
    def reach(context : Context, values : Array(JSON::Any), nodes : Array(Trees::Node)) : Nil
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
        next owner.related(name).each { |node| yield Trees::Attachment.new(node) } unless held && held.holds_values?

        given = owner.attribute_value(name) || next
        if hash = given.as_h?
          hash.each { |found, value| yield Trees::Attachment.new(owner, held.key, value, key: found) }
        elsif list = given.as_a?
          list.each_with_index { |value, at| yield Trees::Attachment.new(owner, held.key, value, index: at) }
        else
          yield Trees::Attachment.new(owner, held.key, given)
        end
      end
    end

    def reach_entries(context : Context, pairs : Array(Entry), nodes : Array(Trees::Node)) : Nil
      owners(context).each { |node| each_entry(node) { |entry| pairs << {entry.key.not_nil!, entry.value.not_nil!} } }
      nodes.concat(search(@selector, context)) if loose? || every?
    end

    def each_entry(node : Trees::Node, & : Trees::Attachment ->) : Nil
      node_type = node.node_type
      attributes = hash_name.try { |name| [node_type.attribute_named(name)].compact } || node_type.attributes.values
      attributes.each do |attribute|
        next unless attribute.collection.hash? && attribute.holds_values?

        attribute_key = attribute.key

        node.json[attribute_key]?.try(&.as_h?).try &.each do |found, value|
          yield Trees::Attachment.new(node, attribute_key, value, key: found) if every? || key.try(&.key?(found))
        end
      end
    end

    private def owners(context : Context) : Array(Trees::Node)
      first = owner.compounds.first?
      return [context.node] unless first && (owner.compounds.size > 1 || !first.simple_selectors.empty?)

      search(owner, context)
    end

    private def read(owner : Trees::Node, name : String, values : Array(JSON::Any), nodes : Array(Trees::Node)) : Nil
      attribute = owner.node_type.attribute_named(name)
      return nodes.concat(owner.related(name)) unless attribute && attribute.holds_values?

      given = owner.attribute_value(name) || return

      values.concat(given.as_a? || given.as_h?.try(&.values) || [given])
    end

    private def search(selector : Syntax::Selector, context : Context) : Array(Trees::Node)
      compounds = selector.compounds
      if compounds.first.root? && compounds.size > 1
        root = context.root || return [] of Trees::Node
        return [] of Trees::Node unless compounds.first.matches?(root)
        first = compounds[1]
        reached = context.index.try(&.reaching(first)) if first.combinator.is_a?(Syntax::Descendant)
        return steps(compounds[1..], root, selector) unless reached

        frontier = reached.select { |node| !node.removed? && first.matches?(node) }
        rest = compounds[2..]
        return walk(selector, root) unless rest.each_with_index.all? { |step, at| stepped?(step, at == rest.size - 1) }

        return rest.reduce(frontier) { |found, step| step(found, step) }
      end

      from = compounds.any?(&.ampersand) ? context.ampersand : context.node
      steps = compounds.first.ampersand && bare?(compounds.first) ? compounds[1..] : compounds
      steps(steps, from, selector)
    end

    private def steps(
      steps : Array(Syntax::Compound),
      from : Trees::Node,
      selector : Syntax::Selector,
    ) : Array(Trees::Node)
      return walk(selector, from) unless steps.each_with_index.all? { |step, at| stepped?(step, at == steps.size - 1) }

      steps.reduce([from]) { |frontier, step| step(frontier, step) }
    end

    private def bare?(compound : Syntax::Compound) : Bool
      compound.simple_selectors.empty? && compound.pseudo_node.nil?
    end

    private def stepped?(step : Syntax::Compound, last : Bool) : Bool
      return false if step.ampersand || step.combinator.is_a?(Syntax::Cross)

      last || step.pseudo_node.nil?
    end

    private def step(frontier : Array(Trees::Node), step : Syntax::Compound) : Array(Trees::Node)
      found = [] of Trees::Node
      frontier.each do |node|
        if step.combinator.is_a?(Syntax::Child)
          candidates(node, step).each { |child| found << child if !child.removed? && step.matches?(child) }
        else
          node.each_descendant { |below| found << below if !below.removed? && step.matches?(below) }
        end
      end

      frontier.size > 1 ? found.uniq! : found
    end

    private def candidates(node : Trees::Node, step : Syntax::Compound) : Array(Trees::Node)
      id = step.find(Selectors::IdSelector)
      return node.children if id.nil? || id.exact? || id.prefix?

      node.children_keyed(id.id)
    end

    private def walk(selector : Syntax::Selector, from : Trees::Node) : Array(Trees::Node)
      found = [] of Trees::Node
      from.each_descendant { |node| found << node if !node.removed? && selector.matches?(node, from) }

      found
    end
  end
end
