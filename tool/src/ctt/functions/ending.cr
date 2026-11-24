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

    def given(selectors : Transforming::SelectorChecker) : Given
      attribute.try { |name| return held(name, selectors) }
      return entry(selectors) if key || values_hash?(selectors)
      return Given.values(Array(String).new, GivenShape::List) if selectors.ends_on_item_of_values?(@selector)

      Given.nodes(selectors.node_type_of(@selector).try(&.keyword) || Given::NODE)
    end

    private def held(name : String, selectors : Transforming::SelectorChecker) : Given
      schema = selectors.schema || return Given.values(Array(String).new, GivenShape::List)
      owners = schema.node_types_for(selectors.named_type_of(@selector))
      owners.each do |owner|
        linked = linked(schema, owner, name) || next

        return Given.nodes(linked)
      end

      Given.values(types(owners, name), GivenShape::List)
    end

    private def linked(schema : Domain::Schema, owner : Domain::NodeType, name : String) : String?
      field = owner.field(name) || return schema.parent(owner, name).try(&.keyword)
      schema.held(owner, field).try { |child| return child.keyword }

      owner.references[field]?.try { |pointed| Domain::Naming.kebab(pointed) }
    end

    private def entry(selectors : Transforming::SelectorChecker) : Given
      name = hash_name || return Given.either
      schema = selectors.schema || return Given.values(Array(String).new, GivenShape::List)
      owners = schema.node_types_for(selectors.node_type_of(@selector, @selector.compounds.size - 2))

      Given.values(types(owners, name), GivenShape::List)
    end

    private def values_hash?(selectors : Transforming::SelectorChecker) : Bool
      return false unless every?

      name = hash_name || return false
      schema = selectors.schema || return false
      owners = schema.node_types_for(selectors.node_type_of(@selector, @selector.compounds.size - 2))
      owners.any? { |owner| owner.field(name).try { |field| owner.hash?(field) && owner.holds_values?(field) } }
    end

    private def types(owners : Array(Domain::NodeType), name : String) : Array(String)
      owners.flat_map { |owner| owner.field(name).try { |field| owner.declared_types(field) } || [] of String }.uniq
    end

    def reach(context : Context, values : Array(JSON::Any), nodes : Array(Domain::Node)) : Nil
      if key || every?
        owners(context).each { |node| each_entry(node) { |_, _, value| values << value } }
        nodes.concat(Search.nodes(@selector, context)) if loose? || every?
      elsif name = attribute
        owners(context).each { |node| read(node, name, values, nodes) }
      else
        nodes.concat(Search.nodes(@selector, context))
      end
    end

    def reach_entries(context : Context, pairs : Array(Entry), nodes : Array(Domain::Node)) : Nil
      owners(context).each { |node| each_entry(node) { |_, found, value| pairs << {found, value} } }
      nodes.concat(Search.nodes(@selector, context)) if loose? || every?
    end

    def each_entry(node : Domain::Node, & : String, String, JSON::Any ->) : Nil
      node_type = node.node_type
      fields = hash_name.try { |name| [node_type.field(name)].compact } || node_type.hashes
      fields.each do |field|
        next unless node_type.hash?(field) && node_type.holds_values?(field)

        node.json[field]?.try(&.as_h?).try &.each do |found, value|
          yield field, found, value if every? || key.try(&.key?(found))
        end
      end
    end

    private def owners(context : Context) : Array(Domain::Node)
      first = owner.compounds.first?
      return [context.node] unless first && (owner.compounds.size > 1 || !first.simple_selectors.empty?)

      Search.nodes(owner, context)
    end

    private def read(owner : Domain::Node, name : String, values : Array(JSON::Any), nodes : Array(Domain::Node)) : Nil
      node_type = owner.node_type
      field = node_type.field(name)
      return nodes.concat(owner.related(name)) unless field && node_type.holds_values?(field)

      given = owner.field(name) || return

      values.concat(given.as_a? || given.as_h?.try(&.values) || [given])
    end
  end
end
