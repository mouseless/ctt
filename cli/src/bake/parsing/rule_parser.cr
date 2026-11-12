require "./token_nonterminals"

module Bake::Parsing
  class RuleParser
    include TokenNonterminals

    def initialize(@parsers : ParserRegistry)
    end

    # The rule, and the rules nested in it, in the order they're written,
    # each selecting relative to `parent`'s selectors and taking its orders.
    def parse(parent : Syntax::Rule? = nil) : Array(Syntax::Rule)
      first = cursor.current
      selectors = [@parsers.selector.parse]
      while cursor.accept?(TokenKind::Comma)
        selectors << @parsers.selector.parse
      end
      if parent
        @parsers.keeping { check_ampersand_types(selectors, parent.selectors) }
        selectors = parent.selectors.flat_map { |outer| selectors.map(&.nested_in(outer)) }
      end

      order, default = read_suffix
      @parsers.keeping { raise DefaultPlacementError.new(first.position) if default }

      rules = [] of Syntax::Rule
      orders = (parent.try(&.orders) || [] of Syntax::OrderSpec) + [order].compact
      parse_block(Syntax::Rule.new(selectors, [] of Syntax::Declaration, first.position, first.comment, orders), rules)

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

    # A rule's or a node's `{ ... }`, into `rules` as written: `rule` takes
    # its declarations up to a nested rule or a node's block, each a rule of
    # its own, and a copy of it those after, so each counts where it stands.
    private def parse_block(rule : Syntax::Rule, rules : Array(Syntax::Rule)) : Nil
      open = cursor.expect(TokenKind::LeftBrace, "{")
      rules << rule
      segment = rule.as(Syntax::Rule?)
      cursor.until_closed(open) do
        @parsers.recovering do
          next if cursor.accept?(TokenKind::Semicolon)

          if cursor.current.kind.custom_property?
            raise Diagnostics::NotSupportedError.new(cursor.current.position, cursor.current.text)
          end
          if @parsers.declaration.rule_ahead?
            rules.concat(parse(rule))
            next segment = nil
          end

          declaration = @parsers.declaration.parse
          unless segment
            segment = rule.copy_with(declarations: [] of Syntax::Declaration)
            rules << segment
          end
          segment.declarations << declaration
          next unless declaration.value.kind.block?

          parse_block(block_rule(rule, declaration), rules)
          segment = nil
          # `a: { ... }, { ... }`, a list's items, each a value of its own.
          while cursor.accept?(TokenKind::Comma)
            declaration.values << Syntax::Value.new(Syntax::ValueKind::Block, "{…}", cursor.current.position)
            parse_block(block_rule(rule, declaration), rules)
          end
        end
      end
    end

    # A node's `{ ... }`, a rule of its own on the node its attribute holds,
    # in a list the item it adds, taking the orders around it.
    private def block_rule(rule : Syntax::Rule, declaration : Syntax::Declaration) : Syntax::Rule
      held = rule.selectors.map(&.holding(declaration.property, cursor.current.position))
      orders = rule.orders + [declaration.order].compact

      Syntax::Rule.new(held, [] of Syntax::Declaration, cursor.current.position, nil, orders, true)
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
