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

      Syntax::Compound.new(element, filters)
    end

    private def parse_filter : Filters::Filter
      marker = cursor.advance
      name = cursor.current
      cursor.fail(name, "expected a name right after '#{marker.text}'") if name.spaced || !name.kind.name?
      cursor.advance

      case marker.kind
      when .colon?
        cursor.fail(marker, "unknown kind or pseudo-class ':#{name.text}'") unless Filters::KindFilter::KINDS.includes?(name.text)
        Filters::KindFilter.new(name.text, marker.position)
      when .hash?
        Filters::NameFilter.new(name.text, marker.position)
      else
        Filters::AnnotationFilter.new(name.text, marker.position)
      end
    end

    private def compound_start? : Bool
      element_start? || filter_start?
    end

    private def element_start? : Bool
      cursor.current.kind.name? || cursor.current.kind.star?
    end

    private def filter_start? : Bool
      kind = cursor.current.kind

      kind.colon? || kind.hash? || kind.dot?
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
