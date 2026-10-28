module Bake::Parsing
  class DefineParser
    SUPPORTED = "annotation"

    def initialize(@parsers : ParserRegistry)
    end

    def parse : Array(Syntax::AnnotationDefinition)
      cursor.advance
      kind = cursor.expect_name
      cursor.fail(kind, "'#{SheetParser::DEFINE} #{kind.text}' is not supported yet") unless kind.text == SUPPORTED
      open = cursor.expect(TokenKind::LeftBrace, "{")
      definitions = [] of Syntax::AnnotationDefinition
      cursor.until_closed(open) { definitions << parse_annotation }

      definitions
    end

    private def parse_annotation : Syntax::AnnotationDefinition
      name = cursor.expect_name
      open = cursor.expect(TokenKind::LeftBrace, "{")
      properties = {} of String => Array(String)
      cursor.until_closed(open) do
        property = cursor.expect_name
        cursor.expect_assignment
        properties[property.text] = parse_values
        cursor.end_statement
      end

      Syntax::AnnotationDefinition.new(name.text, name.position, properties)
    end

    private def parse_values : Array(String)
      values = [cursor.expect_name.text]
      while cursor.accept?(TokenKind::Pipe)
        values << cursor.expect_name.text
      end

      values
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
