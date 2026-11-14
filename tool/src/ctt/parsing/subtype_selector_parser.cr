module Ctt::Parsing
  # `<subtype-selector>`: `#x`, `.x`, `[x]` or a pseudo-extension, `:x`;
  # and `<subtype-selectors>`, one or more of them.
  class SubtypeSelectorParser
    ATTR = "attr"

    # The language's own pseudo-extensions taking no argument, not built yet.
    UNBUILT_PSEUDO = {"root", "scope", "first-child", "last-child", "only-child"}

    def initialize(@parsers : ParserRegistry)
    end

    # Whether one starts at the cursor.
    def start? : Bool
      kind = cursor.current.kind

      kind.colon? || kind.hash? || kind.dot? || kind.dot_dot? || kind.left_bracket?
    end

    def parse : Selectors::SimpleSelector
      marker = cursor.advance
      return @parsers.attribute_selector.parse(marker) if marker.kind.left_bracket?

      if marker.kind.hash? && cursor.attached?(TokenKind::LeftParen)
        raise Diagnostics::NotSupportedError.new(marker.position, "#(…)")
      end

      name = cursor.expect_attached_name(marker)
      raise Diagnostics::NotSupportedError.new(marker.position, "..#{name.text}") if marker.kind.dot_dot?
      return parse_pseudo_extension(marker, name) if marker.kind.colon?
      return Selectors::IdSelector.new(name.text, marker.position, name.exact) if marker.kind.hash?
      return Selectors::ExtensionSelector.new(name.text, marker.position) unless cursor.attached?(TokenKind::LeftParen)

      # `.ui-route([path="orders"])`, short for `[ui-route[path="orders"]]`:
      # the child node passing every selector.
      cursor.advance
      simple_selectors = parse_subtype_selectors
      cursor.expect(TokenKind::RightParen, ")")

      Selectors::AttributeNodeSelector.new(
        name.text,
        marker.position,
        simple_selectors,
        Selectors::AttributeNodeSelector::Form::Call,
      )
    end

    # `<subtype-selectors>`, as many as follow.
    def parse_subtype_selectors : Array(Selectors::SimpleSelector)
      simple_selectors = [] of Selectors::SimpleSelector
      while start?
        simple_selectors << parse
      end

      simple_selectors
    end

    # `<pseudo-extension>`: `:attr(...)`, the long form of brackets, or a
    # node type's name, short for `:source-type()`; others come later.
    private def parse_pseudo_extension(marker : Token, name : Token) : Selectors::SimpleSelector
      if cursor.attached?(TokenKind::LeftParen)
        raise Diagnostics::NotSupportedError.new(marker.position, ":#{name.text}()") unless name.text == ATTR

        cursor.advance
        return @parsers.attribute_selector.parse(marker, TokenKind::RightParen)
      end
      raise Diagnostics::NotSupportedError.new(marker.position, ":#{name.text}") if UNBUILT_PSEUDO.includes?(name.text)

      Selectors::TypeSelector.new(name.text, marker.position, pseudo: true)
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
