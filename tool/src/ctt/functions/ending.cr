module Ctt::Functions
  struct Ending
    getter owner : Syntax::Selector
    getter attribute : String?
    getter key : Selectors::IdSelector?
    getter? every : Bool

    def initialize(@selector : Syntax::Selector)
      last = selector.compounds.last
      @attribute = last.pseudo_node.try(&.name)
      alone = last.simple_selectors.size == 1 && last.pseudo_node.nil? && last.combinator.is_a?(Syntax::Child)
      @key = last.simple_selectors.first.as?(Selectors::IdSelector) if alone
      @every = @key.nil? && Ending.every_entry?(selector)
      @owner = @key || @every ? Syntax::Selector.new(selector.compounds[0...-1], selector.text) : selector
    end

    def self.every_entry?(selector : Syntax::Selector) : Bool
      last = selector.compounds.last
      return false unless last.pseudo_node.nil? && last.combinator.is_a?(Syntax::Child)
      return false unless last.simple_selectors.all?(Selectors::ItemSelector)

      selector.compounds.size > 1
    end

    def hash_name : String?
      owner.compounds.last?.try(&.pseudo_node).try(&.name) if key || every?
    end

    def entries? : Bool
      !key.nil? || every?
    end

    def loose? : Bool
      entries? && hash_name.nil?
    end

    def given(selectors : Selectors::SelectorChecker) : Given
      attribute.try { |name| return held(name, selectors) }
      return entry(selectors) if key || values_hash?(selectors)
      if selectors.ends_on_item_of_values?(@selector)
        return Given.values(Array(Attributes::DataType).new, GivenShape::List)
      end

      Given.nodes(selectors.node_type_of(@selector).try(&.keyword) || Given::NODE)
    end

    private def held(name : String, selectors : Selectors::SelectorChecker) : Given
      schema = selectors.schema || return Given.values(Array(Attributes::DataType).new, GivenShape::List)
      owners = schema.node_types_for(selectors.named_type_of(@selector))
      owners.each do |owner|
        linked = linked(schema, owner, name) || next

        return Given.nodes(linked)
      end

      Given.values(types(owners, name), GivenShape::List)
    end

    private def linked(schema : Schemas::Schema, owner : Schemas::NodeType, name : String) : String?
      attribute = owner.attribute_named(name) || return schema.parent(owner, name).try(&.keyword)

      Given.read(attribute, schema).node
    end

    private def entry(selectors : Selectors::SelectorChecker) : Given
      name = hash_name || return Given.either
      schema = selectors.schema || return Given.values(Array(Attributes::DataType).new, GivenShape::List)
      owners = hash_owners(schema, selectors)

      Given.values(types(owners, name), GivenShape::List)
    end

    private def values_hash?(selectors : Selectors::SelectorChecker) : Bool
      return false unless every?

      name = hash_name || return false
      schema = selectors.schema || return false
      owners = hash_owners(schema, selectors)
      owners.any? { |owner| owner.attribute_named(name).try { |held| held.collection.hash? && held.holds_values? } }
    end

    private def types(owners : Array(Schemas::NodeType), name : String) : Array(Attributes::DataType)
      owners.flat_map { |owner| owner.attribute_named(name).try(&.data_types) || [] of Attributes::DataType }.uniq
    end

    def reach(context : Context, values : Array(JSON::Any), nodes : Array(Trees::Node)) : Nil
      if key || every?
        owners(context).each { |node| each_entry(node) { |_, _, value| values << value } }
        nodes.concat(search(@selector, context)) if loose? || every?
      elsif name = attribute
        owners(context).each { |node| read(node, name, values, nodes) }
      else
        nodes.concat(search(@selector, context))
      end
    end

    def reach_entries(context : Context, pairs : Array(Entry), nodes : Array(Trees::Node)) : Nil
      owners(context).each { |node| each_entry(node) { |_, found, value| pairs << {found, value} } }
      nodes.concat(search(@selector, context)) if loose? || every?
    end

    def each_entry(node : Trees::Node, & : String, String, JSON::Any ->) : Nil
      node_type = node.node_type
      attributes = hash_name.try { |name| [node_type.attribute_named(name)].compact } || node_type.attributes.values
      attributes.each do |attribute|
        next unless attribute.collection.hash? && attribute.holds_values?

        attribute_key = attribute.key

        node.json[attribute_key]?.try(&.as_h?).try &.each do |found, value|
          yield attribute_key, found, value if every? || key.try(&.key?(found))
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

        frontier = reached.select { |node| node.attached? && first.matches?(node) }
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
          candidates(node, step).each { |child| found << child if child.attached? && step.matches?(child) }
        else
          node.each_descendant { |below| found << below if below.attached? && step.matches?(below) }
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
      from.each_descendant { |node| found << node if node.attached? && selector.matches?(node, from) }

      found
    end

    def value_entries?(selectors : Selectors::SelectorChecker) : Bool
      return false unless key || every?

      hashes = value_hashes(selectors)
      name = hash_name || return !hashes.empty?

      hashes.includes?(name.naming.kebab)
    end

    def places(selectors : Selectors::SelectorChecker) : Array(Syntax::ContentPlace)
      attribute.try { |name| return [Syntax::ContentPlace.new(name)] }
      return [] of Syntax::ContentPlace unless value_entries?(selectors)

      names = hash_name.try { |name| [name] } || value_hashes(selectors)
      names.map { |name| Syntax::ContentPlace.new(name, entries: true, key: key, loose: loose?) }
    end

    def loose_every? : Bool
      every? && loose?
    end

    def loose_key? : Bool
      last = @selector.compounds.last
      id = last.simple_selectors.first?.as?(Selectors::IdSelector) if last.simple_selectors.size == 1

      @selector.compounds[-2]?.try(&.pseudo_node).nil? && !id.nil?
    end

    private def value_hashes(selectors : Selectors::SelectorChecker) : Array(String)
      schema = selectors.schema || return [] of String
      owners = hash_owners(schema, selectors)
      owners.flat_map do |owner|
        hashes = owner.attributes.values.select { |held| held.collection.hash? && held.holds_values? }
        hashes.map { |held| held.key.naming.kebab }
      end.uniq
    end

    def placed_owner(place : Syntax::ContentPlace) : Syntax::Selector
      compounds = place.entries ? @selector.compounds[0...-1] : @selector.compounds
      last = compounds.last.copy_with(pseudo_node: nil)

      @selector.copy_with(compounds: compounds[0...-1] + [last])
    end

    private def hash_owners(schema : Schemas::Schema, selectors : Selectors::SelectorChecker) : Array(Schemas::NodeType)
      schema.node_types_for(selectors.node_type_of(@selector, @selector.compounds.size - 2))
    end
  end
end
