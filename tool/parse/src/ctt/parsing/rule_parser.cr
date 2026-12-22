require "./token_nonterminals"
require "./registered_parser"

module Ctt::Parsing
  class RuleParser
    include RegisteredParser
    include TokenNonterminals

    EMPTY_BLOCK = "empty-block"

    def parse(
      parent : Syntax::Rule? = nil,
      allowed : Set(String) = Set(String).new,
    ) : Array(Syntax::Rule)
      first = cursor.current
      selectors = @parsers.selector_list.parse.map(&.scoped)
      if parent
        recovery.keeping { check_ampersand_types(selectors, parent.selectors) }
        selectors = parent.selectors.flat_map { |outer| selectors.map(&.nested_in(outer)) }
      else
        selectors = selectors.map(&.at_top)
      end

      suffix = cursor.index
      order, default, allowances = read_suffix
      markers = cursor.tokens_since(suffix).map { |token| Syntax::Marker.new(token.text.strip, token.position) }
      default.try { |at| recovery.keeping { raise DefaultPlacementError.new(at) } }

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
        allowed: allowed + allowances.flat_map(&.codes).to_set + (parent.try(&.allowed) || Set(String).new),
        markers: markers,
      )
      errors = recovery.errors.size
      @parsers.block.parse(rule, rules)
      lone = rules.size == 1 && rules[0].error.nil? && rule.declarations.empty? && recovery.errors.size == errors
      warn_empty(rule) if lone && !rule.allows?(EMPTY_BLOCK)
      rules[0] = rule.copy_with(only_nested: true) if rules.size > 1 && rule.declarations.empty?

      rules
    end

    private def warn_empty(rule : Syntax::Rule) : Nil
      warning = Diagnostics::Diagnostic::SEVERITY_WARNING
      problem = "'#{rule.text}' has an empty block"
      recovery.warnings << Diagnostics::Diagnostic.at(rule.position, warning, problem, code: EMPTY_BLOCK)
    end

    private def check_ampersand_types(selectors : Array(Syntax::Selector), parents : Array(Syntax::Selector)) : Nil
      selectors.each do |selector|
        pasted = selector.compounds.find(&.ampersand).try { |at| type_selector(at) } || next
        named = parents.compact_map { |outer| type_selector(outer.compounds.last) }.first? || next

        raise TypeOnParentTypeError.new(pasted.position, named.name, pasted.name)
      end
    end

    private def type_selector(compound : Syntax::Compound) : Selectors::SimpleSelector?
      compound.simple_selectors.find(&.pasted_type_name)
    end
  end
end
