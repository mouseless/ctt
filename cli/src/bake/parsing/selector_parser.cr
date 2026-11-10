module Bake::Parsing
  class SelectorParser
    ATTR = "attr"

    def initialize(@parsers : ParserRegistry)
    end

    def parse : Syntax::Selector
      start = cursor.index
      compounds = [parse_compound]
      while cursor.current.spaced && compound_start?
        compounds << parse_compound
      end

      raise Diagnostics::NotSupportedError.new(cursor.current.position, ">") if cursor.current.kind.greater?

      Syntax::Selector.new(compounds, cursor.text_since(start))
    end

    def parse_alone : Syntax::Selector
      selector = parse
      raise AfterSelectorError.new(cursor.current.position, cursor.describe(cursor.current)) unless cursor.at_end?

      selector
    end

    private def parse_compound : Syntax::Compound
      start = cursor.current
      element = element_start? ? cursor.advance : nil
      filters = [] of Filters::Filter
      # In enrich targets the element is the node's kind; `*` is any.
      filters << Filters::KindFilter.new(element.text, element.position) if element && element.kind.name?
      while filter_start?
        break if cursor.current.spaced && (element || !filters.empty?)

        filters << parse_filter
      end

      alone = element.nil? && filters.empty?
      pseudo_element = parse_pseudo_element if cursor.current.kind.double_colon? && (alone || !cursor.current.spaced)
      if element.nil? && filters.empty? && pseudo_element.nil?
        raise ExpectedError.new(start.position, "a selector", cursor.describe(start))
      end

      Syntax::Compound.new(filters, start.position, pseudo_element)
    end

    # `::name`, or `::name(filters)` picking instances by their properties.
    def parse_pseudo_element : Syntax::PseudoElement
      marker = cursor.advance
      name = expect_attached_name(marker)

      Syntax::PseudoElement.new(name.text, marker.position, instance_filters)
    end

    # `.name([...])`, `::name([...])`: the properties one instance must have.
    private def instance_filters : Array(Filters::FieldFilter)
      return [] of Filters::FieldFilter unless attached?(TokenKind::LeftParen)

      cursor.advance
      filters = parse_properties
      cursor.expect(TokenKind::RightParen, ")")

      filters
    end

    # `[method="GET"][name]`: an annotation's own properties, as
    # `:annotation()` and `::name()` take them.
    private def parse_properties : Array(Filters::FieldFilter)
      filters = [] of Filters::FieldFilter
      while cursor.current.kind.left_bracket?
        filter = parse_field(cursor.advance)
        raise PropertyFilterError.new(filter.position) unless filter.is_a?(Filters::FieldFilter)

        filters << filter
      end

      filters
    end

    private def parse_filter : Filters::Filter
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
        Filters::KindFilter.new(name.text, marker.position, pseudo: true)
      when .hash?
        Filters::NameFilter.new(name.text, marker.position)
      else
        return Filters::MarkFilter.new(name.text, marker.position) unless attached?(TokenKind::LeftParen)

        parse_child_filters(marker, name)
      end
    end

    # `.ui-route([path="orders"])`, short for `[ui-route[path="orders"]]`:
    # the child node passing every filter.
    private def parse_child_filters(marker : Token, name : Token) : Filters::ReferenceFilter
      cursor.advance
      filters = [] of Filters::Filter
      while filter_start?
        filters << parse_filter
      end

      cursor.expect(TokenKind::RightParen, ")")

      Filters::ReferenceFilter.new(name.text, marker.position, filters)
    end

    # `:annotation(name [filters])` and `:attr(...)`, the long form of
    # brackets; other pseudo-classes come later.
    private def parse_pseudo(marker : Token, name : Token) : Filters::Filter
      if name.text == ATTR
        cursor.advance
        return parse_field(marker, TokenKind::RightParen)
      end
      unless name.text == Filters::AnnotationFilter::PSEUDO
        raise Diagnostics::NotSupportedError.new(marker.position, ":#{name.text}()")
      end

      cursor.advance
      named = cursor.expect_name
      filters = parse_properties
      cursor.expect(TokenKind::RightParen, ")")

      Filters::AnnotationFilter.new(named.text, marker.position, filters)
    end

    # `[field]`, `[field op value]` with quoted text, a number or a boolean,
    # or `[field filters]` on the node a field leads to; `[a.b ...]` is
    # `[a[b ...]]`. Inside `:attr(...)` the same, closed by `)`.
    private def parse_field(open : Token, close : TokenKind = TokenKind::RightBracket) : Filters::Filter
      path = [cursor.expect_name]
      while attached?(TokenKind::Dot) && cursor.peek.kind.name? && !cursor.peek.spaced
        cursor.advance
        path << cursor.expect_name
      end

      inner = parse_attribute_filter(open, path.last, close)
      path[0...-1].reverse.reduce(inner) do |filter, step|
        Filters::ReferenceFilter.new(step.text, open.position, [filter]).as(Filters::Filter)
      end
    end

    # What follows an attribute in a filter: nothing, an operator and its
    # operand, or the filters of the node it leads to.
    private def parse_attribute_filter(open : Token, field : Token, close : TokenKind) : Filters::Filter
      if cursor.current.kind == close
        cursor.advance
        return Filters::FieldFilter.new(field.text, open.position)
      end

      return parse_reference(open, field, close) if filter_start?

      operator = cursor.current
      if Filters::FieldFilter::RANGES.includes?(operator.text)
        raise Diagnostics::NotSupportedError.new(operator.position, operator.text)
      end

      unless Filters::FieldFilter::OPERATORS.includes?(operator.text)
        raise ExpectedError.new(
          operator.position,
          "'=', '^=', '$=', '*=' or '#{closing(close)}'",
          cursor.describe(operator),
        )
      end

      cursor.advance
      value = cursor.current
      kind = case value.kind
             when .text?   then Syntax::ValueKind::Text
             when .number? then Syntax::ValueKind::Number
             when .name?   then literal_kind(value)
             else               raise value_expected(value, operator)
             end
      cursor.advance
      cursor.expect(close, closing(close))

      Filters::FieldFilter.new(
        field.text,
        open.position,
        operator.text,
        Syntax::Value.new(kind, value.text, value.position),
      )
    end

    private def value_expected(value : Token, operator : Token) : ExpectedError
      ExpectedError.new(value.position, "a value after '#{operator.text}'", cursor.describe(value))
    end

    # `true`, `false` or `none`; any other name is text left unquoted.
    private def literal_kind(value : Token) : Syntax::ValueKind
      Parsing::DeclarationParser::LITERALS[value.text]? || raise Baking::BareNameError.new(value.position, value.text)
    end

    # The referenced node's filters, brackets included: `[base[is-public]]`.
    private def parse_reference(open : Token, field : Token, close : TokenKind) : Filters::ReferenceFilter
      filters = [] of Filters::Filter
      while filter_start?
        filters << parse_filter
      end

      cursor.expect(close, closing(close))

      Filters::ReferenceFilter.new(field.text, open.position, filters)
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
      element_start? || filter_start? || cursor.current.kind.double_colon?
    end

    private def element_start? : Bool
      cursor.current.kind.name? || cursor.current.kind.star?
    end

    private def filter_start? : Bool
      kind = cursor.current.kind

      kind.colon? || kind.hash? || kind.dot? || kind.dot_dot? || kind.left_bracket?
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
