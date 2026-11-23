require "./token_nonterminals"
require "./registered_parser"

module Ctt::Parsing
  # `<rule>`: a selector list, an order, and its block.
  class RuleParser
    include RegisteredParser
    include TokenNonterminals

    # The rule, and the rules nested in it, in the order they're written,
    # each selecting relative to `parent`'s selectors and taking its orders;
    # `optional` when its at-rule is.
    def parse(parent : Syntax::Rule? = nil, optional : Bool = false) : Array(Syntax::Rule)
      first = cursor.current
      selectors = @parsers.selector_list.parse
      if parent
        recovery.keeping { check_ampersand_types(selectors, parent.selectors) }
        selectors = parent.selectors.flat_map { |outer| selectors.map(&.nested_in(outer)) }
      end

      order, default, marker = read_suffix
      recovery.keeping { raise DefaultPlacementError.new(first.position) if default }

      rules = [] of Syntax::Rule
      orders = (parent.try(&.orders) || [] of Syntax::OrderSpec) + [order].compact
      parents = parent.try(&.selectors) || [] of Syntax::Selector
      rule = Syntax::Rule.new(
        selectors,
        [] of Syntax::Declaration,
        first.position,
        first.comment,
        orders,
        parents: parents,
        optional: optional || !marker.nil? || parent.try(&.optional) || false,
      )
      @parsers.block.parse(rule, rules)

      rules
    end

    # `method&` under `class`: `&` pastes the parent's selector, type selector
    # and all, so a type selector before it fits only a parent naming none.
    private def check_ampersand_types(selectors : Array(Syntax::Selector), parents : Array(Syntax::Selector)) : Nil
      selectors.each do |selector|
        pasted = selector.compounds.find(&.ampersand).try { |at| type_selector(at) } || next
        named = parents.compact_map { |outer| type_selector(outer.compounds.last) }.first? || next

        raise TypeOnParentTypeError.new(pasted.position, named.name, pasted.name)
      end
    end

    # A compound's type selector, not one written as a pseudo-extension, `:x`.
    private def type_selector(compound : Syntax::Compound) : Selectors::SimpleSelector?
      compound.simple_selectors.find { |simple| simple.is_a?(Selectors::TypeSelector) && !simple.pseudo? }
    end
  end
end
