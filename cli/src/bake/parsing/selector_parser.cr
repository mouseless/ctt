module Bake::Parsing
  class SelectorParser
    ATTR = "attr"

    # Bake's own pseudo-extensions taking no argument, not built yet.
    UNBUILT_PSEUDO = {"root", "scope", "first-child", "last-child", "only-child"}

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

    # Compounds joined by a space, or by `>`, which may also open a nested
    # rule's selector.
    def parse : Syntax::Selector
      start = cursor.index
      compounds = [parse_compound(cursor.accept?(TokenKind::Greater) ? Syntax::Child.new : Syntax::Descendant.new)]
      loop do
        current = cursor.current
        if current.kind.in?(UNBUILT_COMBINATORS)
          raise Diagnostics::NotSupportedError.new(current.position, current.text)
        end

        if combinator = COMBINATORS[current.kind]?
          cursor.advance
          compounds << parse_compound(combinator)
        elsif current.spaced && compound_start?
          compounds << parse_compound(Syntax::Descendant.new)
        else
          break
        end
      end

      @parsers.keeping do
        compounds.compact_map(&.ampersand).skip(1).first?.try { |second| raise DoubleAmpersandError.new(second) }
      end

      Syntax::Selector.new(compounds, cursor.text_since(start))
    end

    def parse_alone : Syntax::Selector
      selector = parse
      raise AfterSelectorError.new(cursor.current.position, cursor.describe(cursor.current)) unless cursor.at_end?

      selector
    end

    # `combinator`: how it joins the compound before.
    private def parse_compound(combinator : Syntax::Combinator) : Syntax::Compound
      start = cursor.current
      type = type_selector_start? ? cursor.advance : nil
      # `&`, the parent rule's selector, alone or right after a type selector.
      ampersand = cursor.advance.position if type ? attached?(TokenKind::Ampersand) : cursor.current.kind.ampersand?
      if ampersand && !type && attached?(TokenKind::Name)
        raise TypeAfterAmpersandError.new(cursor.current.position, cursor.current.text)
      end
      simple_selectors = [] of Selectors::SimpleSelector
      # The type selector names the node's type; `*` is any.
      simple_selectors << Selectors::TypeSelector.new(type.text, type.position) if type && type.kind.name?
      while simple_selector_start?
        break if cursor.current.spaced && (type || ampersand || !simple_selectors.empty?)

        simple_selectors << parse_simple_selector
      end

      alone = type.nil? && !ampersand && simple_selectors.empty?
      pseudo_node = parse_pseudo_node if cursor.current.kind.double_colon? && (alone || !cursor.current.spaced)
      if alone && pseudo_node.nil?
        raise ExpectedError.new(start.position, "a selector", cursor.describe(start))
      end

      Syntax::Compound.new(simple_selectors, start.position, pseudo_node, combinator, ampersand)
    end

    # `::name`, an attribute as a part of its node; `::name(subtype-selectors)`, its
    # positions, isn't built yet.
    def parse_pseudo_node : Syntax::PseudoNode
      marker = cursor.advance
      name = expect_attached_name(marker)
      raise Diagnostics::NotSupportedError.new(marker.position, "::#{name.text}(…)") if attached?(TokenKind::LeftParen)

      Syntax::PseudoNode.new(name.text, marker.position)
    end

    private def parse_simple_selector : Selectors::SimpleSelector
      marker = cursor.advance
      return parse_field(marker) if marker.kind.left_bracket?

      if marker.kind.hash? && attached?(TokenKind::LeftParen)
        raise Diagnostics::NotSupportedError.new(marker.position, "#(…)")
      end

      name = expect_attached_name(marker)
      raise Diagnostics::NotSupportedError.new(marker.position, "..#{name.text}") if marker.kind.dot_dot?

      return parse_pseudo(marker, name) if marker.kind.colon? && attached?(TokenKind::LeftParen)

      case marker.kind
      when .colon?
        if UNBUILT_PSEUDO.includes?(name.text)
          raise Diagnostics::NotSupportedError.new(marker.position, ":#{name.text}")
        end

        Selectors::TypeSelector.new(name.text, marker.position, pseudo: true)
      when .hash?
        Selectors::IdSelector.new(name.text, marker.position)
      else
        return Selectors::ExtensionSelector.new(name.text, marker.position) unless attached?(TokenKind::LeftParen)

        parse_subtype_selectors(marker, name)
      end
    end

    # `.ui-route([path="orders"])`, short for `[ui-route[path="orders"]]`:
    # the child node passing every selector.
    private def parse_subtype_selectors(marker : Token, name : Token) : Selectors::AttributeNodeSelector
      cursor.advance
      simple_selectors = [] of Selectors::SimpleSelector
      while simple_selector_start?
        simple_selectors << parse_simple_selector
      end

      cursor.expect(TokenKind::RightParen, ")")

      Selectors::AttributeNodeSelector.new(
        name.text,
        marker.position,
        simple_selectors,
        Selectors::AttributeNodeSelector::Form::Call,
      )
    end

    # `:attr(...)`, the long form of brackets; other pseudo-extensions come
    # later.
    private def parse_pseudo(marker : Token, name : Token) : Selectors::SimpleSelector
      raise Diagnostics::NotSupportedError.new(marker.position, ":#{name.text}()") unless name.text == ATTR

      cursor.advance
      parse_field(marker, TokenKind::RightParen)
    end

    # `[field]`, `[field matcher value]` with quoted text, a number or a boolean,
    # or `[field selectors]` on the node a field leads to, its selectors as a
    # compound's: `[a.b#x]` is `[a#x.b]`, so a matcher follows the field
    # alone. Inside `:attr(...)` the same, closed by `)`.
    private def parse_field(open : Token, close : TokenKind = TokenKind::RightBracket) : Selectors::SimpleSelector
      parse_attribute_selector(open, cursor.expect_name, close)
    end

    # What follows an attribute in a selector: nothing, a matcher and its
    # operand, or the selectors of the node it leads to.
    private def parse_attribute_selector(open : Token, field : Token, close : TokenKind) : Selectors::SimpleSelector
      if cursor.current.kind == close
        cursor.advance
        return Selectors::AttributeSelector.new(field.text, open.position)
      end

      return parse_reference(open, field, close) if simple_selector_start?

      matcher = cursor.current
      if Selectors::AttributeSelector::RANGES.includes?(matcher.text)
        raise Diagnostics::NotSupportedError.new(matcher.position, matcher.text)
      end

      unless Selectors::AttributeSelector::MATCHERS.includes?(matcher.text)
        raise ExpectedError.new(
          matcher.position,
          "'=', '^=', '$=', '*=', '~=' or '#{closing(close)}'",
          cursor.describe(matcher),
        )
      end

      cursor.advance
      value = cursor.current
      raise Diagnostics::NotSupportedError.new(value.position, "(…)") if value.kind.left_paren?

      kind = case value.kind
             when .text?   then Syntax::ValueKind::Text
             when .number? then Syntax::ValueKind::Number
             when .name?   then literal_kind(value)
             else               raise value_expected(value, matcher)
             end
      cursor.advance
      cursor.expect(close, closing(close))

      Selectors::AttributeSelector.new(
        field.text,
        open.position,
        matcher.text,
        Syntax::Value.new(kind, value.text, value.position),
      )
    end

    private def value_expected(value : Token, matcher : Token) : ExpectedError
      ExpectedError.new(value.position, "a value after '#{matcher.text}'", cursor.describe(value))
    end

    # `true`, `false` or `none`; any other name is text left unquoted.
    private def literal_kind(value : Token) : Syntax::ValueKind
      literal = Parsing::DeclarationParser::LITERALS[value.text]?

      literal || raise Baking::UnquotedTextError.new(value.position, value.text)
    end

    # The referenced node's selectors, brackets included: `[base[is-public]]`.
    private def parse_reference(open : Token, field : Token, close : TokenKind) : Selectors::AttributeNodeSelector
      simple_selectors = [] of Selectors::SimpleSelector
      while simple_selector_start?
        simple_selectors << parse_simple_selector
      end

      cursor.expect(close, closing(close))

      Selectors::AttributeNodeSelector.new(field.text, open.position, simple_selectors)
    end

    private def closing(close : TokenKind) : String
      close.right_bracket? ? "]" : ")"
    end

    private def expect_attached_name(marker : Token) : Token
      name = cursor.current
      raise NameAfterMarkerError.new(name.position, marker.text) if name.spaced || !name.kind.name?

      cursor.advance
    end

    private def attached?(kind : TokenKind) : Bool
      cursor.current.kind == kind && !cursor.current.spaced
    end

    private def compound_start? : Bool
      type_selector_start? || simple_selector_start? ||
        cursor.current.kind.double_colon? || cursor.current.kind.ampersand?
    end

    private def type_selector_start? : Bool
      cursor.current.kind.name? || cursor.current.kind.star?
    end

    private def simple_selector_start? : Bool
      kind = cursor.current.kind

      kind.colon? || kind.hash? || kind.dot? || kind.dot_dot? || kind.left_bracket?
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
