require "./registered_parser"

module Ctt::Parsing
  class SubtypeSelectorParser
    include RegisteredParser

    ATTR        = "attr"
    SOURCE_TYPE = "source-type"

    UNBUILT_PSEUDO = {"scope", "first-child", "last-child", "only-child"}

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

      name = @parsers.token.attached_name(marker)
      @parsers.token.attribute_name(name) if marker.kind.dot?
      raise Diagnostics::NotSupportedError.new(marker.position, "..#{name.text}") if marker.kind.dot_dot?
      return parse_pseudo_extension(marker, name) if marker.kind.colon?
      return Selectors::IdSelector.new(name.text, marker.position, name.exact) if marker.kind.hash?
      return Selectors::ExtensionSelector.new(name.text, marker.position) unless cursor.attached?(TokenKind::LeftParen)

      simple_selectors = cursor.parenthesized(name.text) { parse_subtype_selectors }

      Selectors::AttributeNodeSelector.new(
        name.text,
        marker.position,
        simple_selectors,
        Selectors::AttributeNodeSelector::Form::Call,
      )
    end

    def parse_subtype_selectors : Array(Selectors::SimpleSelector)
      simple_selectors = [] of Selectors::SimpleSelector
      while start?
        simple_selectors << parse
      end

      simple_selectors
    end

    private def parse_pseudo_extension(marker : Token, name : Token) : Selectors::SimpleSelector
      if cursor.attached?(TokenKind::LeftParen)
        return parse_source_type(marker) if name.text == SOURCE_TYPE
        raise Diagnostics::NotSupportedError.new(marker.position, ":#{name.text}()") unless name.text == ATTR

        cursor.advance

        return @parsers.attribute_selector.parse(marker, TokenKind::RightParen)
      end
      raise Diagnostics::NotSupportedError.new(marker.position, ":#{name.text}") if UNBUILT_PSEUDO.includes?(name.text)
      return Selectors::RootSelector.new(name.text, marker.position) if name.text == Selectors::RootSelector::NAME

      Selectors::TypeSelector.new(name.text, marker.position, pseudo: true)
    end

    private def parse_source_type(marker : Token) : Selectors::SimpleSelector
      type = cursor.parenthesized(SOURCE_TYPE) { cursor.expect(TokenKind::Name, "a node type's name") }

      Selectors::TypeSelector.new(type.text, marker.position, pseudo: true, long: true)
    end
  end
end
