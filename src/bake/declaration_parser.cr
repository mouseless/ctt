module Bake
  class DeclarationParser
    def initialize(@parsers : ParserRegistry)
    end

    def parse : Declaration
      property = cursor.expect_name
      cursor.expect_assignment
      value = cursor.expect_name
      cursor.end_statement

      Declaration.new(property.text, value.text, property.position, value.position)
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
