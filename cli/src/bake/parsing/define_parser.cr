module Bake::Parsing
  class DefineParser
    ANNOTATION = "annotation"
    MODEL      = "model"
    METAMODEL  = "metamodel"
    SOURCES    = {MODEL, METAMODEL}
    SRC        = "src"

    def initialize(@parsers : ParserRegistry)
    end

    def parse : Array(Syntax::AnnotationDefinition) | Syntax::Source
      cursor.advance
      kind = cursor.expect_name
      return parse_source(kind) if SOURCES.includes?(kind.text)

      cursor.fail(kind, "'#{SheetParser::DEFINE} #{kind.text}' is not supported yet") unless kind.text == ANNOTATION

      open = cursor.expect(TokenKind::LeftBrace, "{")
      definitions = [] of Syntax::AnnotationDefinition
      cursor.until_closed(open) { definitions << parse_annotation }

      definitions
    end

    private def parse_source(kind : Token) : Syntax::Source
      if cursor.current.kind.json?
        json = cursor.advance

        return Syntax::Source.new(kind.text, kind.position, nil, Syntax::SettingValue.new(json.text, json.position))
      end

      src = nil.as(Syntax::SettingValue?)
      @parsers.configs.parse_body.each do |setting|
        cursor.fail_at(setting.position, "unknown setting '#{setting.name}' in '#{SheetParser::DEFINE} #{kind.text}'; use #{SRC}") unless setting.name == SRC

        src = setting.values.first
      end

      cursor.fail(kind, "'#{SheetParser::DEFINE} #{kind.text}' needs a #{SRC} or inline JSON") unless src

      Syntax::Source.new(kind.text, kind.position, src, nil)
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
