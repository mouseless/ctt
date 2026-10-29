module Bake::Parsing
  class SelectorParser
    def initialize(@parsers : ParserRegistry)
    end

    def parse : Syntax::Selector
      start = cursor.index
      compounds = [parse_compound]
      while cursor.current.spaced && compound_start?
        compounds << parse_compound
      end

      cursor.fail(cursor.current, "'>' is not supported yet") if cursor.current.kind.greater?

      Syntax::Selector.new(compounds, cursor.text_since(start))
    end

    def parse_alone : Syntax::Selector
      selector = parse
      cursor.fail(cursor.current, "unexpected #{cursor.describe(cursor.current)} after the selector") unless cursor.at_end?

      selector
    end

    private def parse_compound : Syntax::Compound
      start = cursor.current
      element = element_start? ? cursor.advance.text : nil
      filters = [] of Filters::Filter
      while filter_start?
        break if cursor.current.spaced && (element || !filters.empty?)

        filters << parse_filter
      end

      cursor.fail(start, "expected a selector, found #{cursor.describe(start)}") if element.nil? && filters.empty?

      Syntax::Compound.new(element, filters, start.position)
    end

    private def parse_filter : Filters::Filter
      marker = cursor.advance
      return parse_field(marker) if marker.kind.left_bracket?

      name = expect_attached_name(marker)
      return parse_pseudo(marker, name) if marker.kind.colon? && attached?(TokenKind::LeftParen)

      case marker.kind
      when .colon?
        Filters::KindFilter.new(name.text, marker.position)
      when .hash?
        Filters::NameFilter.new(name.text, marker.position)
      else
        Filters::AnnotationFilter.new(name.text, marker.position)
      end
    end

    # `:annotation(name [filters])`; other pseudo-classes come later.
    private def parse_pseudo(marker : Token, name : Token) : Filters::Filter
      cursor.fail(marker, "':#{name.text}()' is not supported yet") unless name.text == Filters::AnnotationFilter::PSEUDO

      cursor.advance
      named = cursor.expect_name
      filters = [] of Filters::FieldFilter
      while cursor.current.kind.left_bracket?
        filter = parse_field(cursor.advance)
        cursor.fail_at(filter.position, "an annotation's properties hold values, not members") unless filter.is_a?(Filters::FieldFilter)

        filters << filter
      end

      cursor.expect(TokenKind::RightParen, ")")

      Filters::AnnotationFilter.new(named.text, marker.position, filters)
    end

    # `[field]`, `[field op value]` with a string, a kebab name, a number or
    # a boolean, or `[field filters]` on the member a field references.
    private def parse_field(open : Token) : Filters::Filter
      field = cursor.expect_name
      if cursor.current.kind.right_bracket?
        cursor.advance
        return Filters::FieldFilter.new(field.text, open.position)
      end

      return parse_reference(open, field) if filter_start?

      operator = cursor.current
      unless Filters::FieldFilter::OPERATORS.includes?(operator.text)
        cursor.fail(operator, "expected '=', '^=', '$=', '*=' or ']', found #{cursor.describe(operator)}")
      end

      cursor.advance
      value = cursor.current
      kind = case value.kind
             when .text?   then Syntax::ValueKind::Text
             when .number? then Syntax::ValueKind::Number
             when .name?   then Parsing::DeclarationParser::LITERALS[value.text]? || Syntax::ValueKind::Name
             else               cursor.fail(value, "expected a value after '#{operator.text}', found #{cursor.describe(value)}")
             end
      cursor.advance
      cursor.expect(TokenKind::RightBracket, "]")

      Filters::FieldFilter.new(field.text, open.position, operator.text, Syntax::Value.new(kind, value.text, value.position))
    end

    # One level only: no brackets inside brackets.
    private def parse_reference(open : Token, field : Token) : Filters::ReferenceFilter
      filters = [] of Filters::Filter
      while filter_start?
        cursor.fail(cursor.current, "brackets don't nest; filter one level at a time") if cursor.current.kind.left_bracket?

        filters << parse_filter
      end

      cursor.expect(TokenKind::RightBracket, "]")

      Filters::ReferenceFilter.new(field.text, open.position, filters)
    end

    private def expect_attached_name(marker : Token) : Token
      name = cursor.current
      cursor.fail(name, "expected a name right after '#{marker.text}'") if name.spaced || !name.kind.name?

      cursor.advance
    end

    private def attached?(kind : TokenKind) : Bool
      cursor.current.kind == kind && !cursor.current.spaced
    end

    private def compound_start? : Bool
      element_start? || filter_start?
    end

    private def element_start? : Bool
      cursor.current.kind.name? || cursor.current.kind.star?
    end

    private def filter_start? : Bool
      kind = cursor.current.kind

      kind.colon? || kind.hash? || kind.dot? || kind.left_bracket?
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
