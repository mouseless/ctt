module Ctt::Functions
  struct Ending
    def self.every_entry?(selector : Syntax::Selector) : Bool
      last = selector.compounds.last
      return false unless last.pseudo_node.nil? && last.combinator.is_a?(Syntax::Child)
      return false unless last.simple_selectors.all?(Selectors::ItemSelector)

      selector.compounds.size > 1
    end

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
