module Ctt::Transforming
  module Places
    CONTENT = "content"

    def self.rewrite(rule : Syntax::Rule) : Syntax::Rule
      return rule if rule.declarations.empty?
      return rule unless rule.declarations.all? { |declaration| declaration.property == CONTENT }

      places = rule.selectors.map { |selector| place(selector) }
      first = places.first
      return rule unless first && places.all?(first) && !first.attribute.starts_with?(Compiler::CUSTOM)

      selectors = rule.selectors.map { |selector| owner(selector, first) }
      declarations = rule.declarations.map do |declaration|
        declaration.copy_with(property: first.attribute, place: first)
      end

      rule.copy_with(selectors: selectors, declarations: declarations)
    end

    private def self.place(selector : Syntax::Selector) : Syntax::ContentPlace?
      last = selector.compounds.last
      last.pseudo_node.try { |part| return Syntax::ContentPlace.new(part.name) }
      return nil unless last.combinator.is_a?(Syntax::Child) && last.pseudo_node.nil?

      hash = selector.compounds[-2]?.try(&.pseudo_node) || return nil
      key = last.simple_selectors.first?.as?(Selectors::IdSelector) if last.simple_selectors.size == 1
      every = last.simple_selectors.all?(Selectors::ItemSelector) || last.simple_selectors.empty?
      return nil unless key || every

      Syntax::ContentPlace.new(hash.name, entries: true, key: key)
    end

    private def self.owner(selector : Syntax::Selector, place : Syntax::ContentPlace) : Syntax::Selector
      compounds = place.entries ? selector.compounds[0...-1] : selector.compounds
      last = compounds.last.copy_with(pseudo_node: nil)

      selector.copy_with(compounds: compounds[0...-1] + [last])
    end
  end
end
