module Bake::Parsing
  # `<selector-list>`: complex selectors, each compound selectors joined by
  # combinators, a compound selector a type selector, its subtype selectors
  # and a pseudo-node.
  class SelectorListParser
    # Combinators not built yet: `~`.
    UNBUILT_COMBINATORS = {TokenKind::Tilde}
    # The combinators written as a symbol, each by its record; a space is
    # `Syntax::Descendant`.
    COMBINATORS = {
      TokenKind::Greater => Syntax::Child.new.as(Syntax::Combinator),
      TokenKind::Arrow   => Syntax::Cross.new.as(Syntax::Combinator),
    }

    def initialize(@parsers : ParserRegistry)
    end

    # Complex selectors, separated by commas.
    def parse : Array(Syntax::Selector)
      selectors = [parse_complex_selector]
      while cursor.accept?(TokenKind::Comma)
        selectors << parse_complex_selector
      end

      selectors
    end

    # One complex selector, the whole text, as inspect asks for it.
    def parse_alone : Syntax::Selector
      selector = parse_complex_selector
      raise AfterSelectorError.new(cursor.current.position, cursor.describe(cursor.current)) unless cursor.at_end?

      selector
    end

    # `<complex-selector>`: compound selectors joined by a space, or by `>`,
    # which may also open a nested rule's selector.
    private def parse_complex_selector : Syntax::Selector
      start = cursor.index
      first = cursor.accept?(TokenKind::Greater) ? Syntax::Child.new : Syntax::Descendant.new
      compounds = [parse_compound_selector(first)]
      loop do
        current = cursor.current
        if current.kind.in?(UNBUILT_COMBINATORS)
          raise Diagnostics::NotSupportedError.new(current.position, current.text)
        end

        if combinator = COMBINATORS[current.kind]?
          cursor.advance
          compounds << parse_compound_selector(combinator)
        elsif current.spaced && compound_start?
          compounds << parse_compound_selector(Syntax::Descendant.new)
        else
          break
        end
      end

      @parsers.keeping do
        compounds.compact_map(&.ampersand).skip(1).first?.try { |second| raise DoubleAmpersandError.new(second) }
      end

      Syntax::Selector.new(compounds, cursor.text_since(start))
    end

    # `<compound-selector>`; `combinator`, how it joins the one before.
    private def parse_compound_selector(combinator : Syntax::Combinator) : Syntax::Compound
      start = cursor.current
      type = type_selector_start? ? cursor.advance : nil
      # `&`, the parent rule's selector, alone or right after a type selector.
      at_ampersand = type ? cursor.attached?(TokenKind::Ampersand) : cursor.current.kind.ampersand?
      ampersand = cursor.advance.position if at_ampersand
      if ampersand && !type && cursor.attached?(TokenKind::Name)
        raise TypeAfterAmpersandError.new(cursor.current.position, cursor.current.text)
      end
      simple_selectors = [] of Selectors::SimpleSelector
      # The type selector names the node's type; `*` is any.
      simple_selectors << Selectors::TypeSelector.new(type.text, type.position) if type && type.kind.name?
      while @parsers.subtype_selector.start?
        break if cursor.current.spaced && (type || ampersand || !simple_selectors.empty?)

        simple_selectors << @parsers.subtype_selector.parse
      end

      alone = type.nil? && !ampersand && simple_selectors.empty?
      pseudo_node = parse_pseudo_node if cursor.current.kind.double_colon? && (alone || !cursor.current.spaced)
      if alone && pseudo_node.nil?
        raise ExpectedError.new(start.position, "a selector", cursor.describe(start))
      end

      Syntax::Compound.new(simple_selectors, start.position, pseudo_node, combinator, ampersand)
    end

    # `<pseudo-node>`: `::name`, an attribute as a part of its node;
    # `::name(subtype-selectors)`, its positions, isn't built yet.
    private def parse_pseudo_node : Syntax::PseudoNode
      marker = cursor.advance
      name = cursor.expect_attached_name(marker)
      if cursor.attached?(TokenKind::LeftParen)
        raise Diagnostics::NotSupportedError.new(marker.position, "::#{name.text}(…)")
      end

      Syntax::PseudoNode.new(name.text, marker.position)
    end

    private def compound_start? : Bool
      type_selector_start? || @parsers.subtype_selector.start? ||
        cursor.current.kind.double_colon? || cursor.current.kind.ampersand?
    end

    private def type_selector_start? : Bool
      cursor.current.kind.name? || cursor.current.kind.star?
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
