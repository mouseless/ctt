module Ctt::Transforming
  module Places
    CONTENT = "content"

    def self.rewrite(rule : Syntax::Rule, selectors : SelectorChecker) : Array(Syntax::Rule)
      return [rule] if rule.declarations.empty?
      return [rule] unless rule.declarations.all? { |declaration| declaration.property == CONTENT }

      pairs = [] of {Syntax::Selector, Syntax::ContentPlace}
      nodes = [] of Syntax::Selector
      rule.selectors.each do |selector|
        places = places(selector, selectors)
        places.each { |place| pairs << {selector, place} }
        nodes << selector if places.empty? || loose_key?(selector) || loose_every?(selector)
      end
      return [rule] if pairs.empty?

      placed = pairs.group_by(&.[1]).map do |place, grouped|
        owners = grouped.map { |selector, _| owner(selector, place) }
        declarations = rule.declarations.map do |declaration|
          declaration.copy_with(property: place.attribute, place: place)
        end

        rule.copy_with(selectors: owners, declarations: declarations)
      end

      nodes.empty? ? placed : placed + [rule.copy_with(selectors: nodes)]
    end

    def self.entries?(selector : Syntax::Selector, selectors : SelectorChecker) : Bool
      ending = Functions::Ending.new(selector)
      return false unless ending.key || ending.every?

      hashes = value_hashes(selector, selectors)
      name = ending.hash_name || return !hashes.empty?

      hashes.includes?(Domain::Naming.kebab(name))
    end

    private def self.places(selector : Syntax::Selector, selectors : SelectorChecker) : Array(Syntax::ContentPlace)
      ending = Functions::Ending.new(selector)
      ending.attribute.try { |name| return [Syntax::ContentPlace.new(name)] }
      return [] of Syntax::ContentPlace unless entries?(selector, selectors)

      names = ending.hash_name.try { |name| [name] } || value_hashes(selector, selectors)
      names.map { |name| Syntax::ContentPlace.new(name, entries: true, key: ending.key, loose: ending.loose?) }
    end

    private def self.loose_every?(selector : Syntax::Selector) : Bool
      ending = Functions::Ending.new(selector)

      ending.every? && ending.loose?
    end

    private def self.loose_key?(selector : Syntax::Selector) : Bool
      last = selector.compounds.last
      key = last.simple_selectors.first?.as?(Selectors::IdSelector) if last.simple_selectors.size == 1

      selector.compounds[-2]?.try(&.pseudo_node).nil? && !key.nil?
    end

    private def self.value_hashes(selector : Syntax::Selector, selectors : SelectorChecker) : Array(String)
      schema = selectors.schema || return [] of String
      owners = schema.node_types_for(selectors.node_type_of(selector, selector.compounds.size - 2))
      owners.flat_map do |owner|
        owner.hashes.select { |field| owner.holds_values?(field) }.map { |field| Domain::Naming.kebab(field) }
      end.uniq
    end

    private def self.owner(selector : Syntax::Selector, place : Syntax::ContentPlace) : Syntax::Selector
      compounds = place.entries ? selector.compounds[0...-1] : selector.compounds
      last = compounds.last.copy_with(pseudo_node: nil)

      selector.copy_with(compounds: compounds[0...-1] + [last])
    end
  end
end
