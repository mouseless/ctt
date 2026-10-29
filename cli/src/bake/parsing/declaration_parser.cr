module Bake::Parsing
  class DeclarationParser
    def initialize(@parsers : ParserRegistry)
    end

    def parse : Syntax::Declaration
      property = cursor.expect_name
      cursor.expect_assignment
      value = cursor.expect_name
      order, default = @parsers.orders.parse
      cursor.fail(property, "'!default' is not supported yet") if default

      cursor.end_statement

      Syntax::Declaration.new(property.text, value.text, property.position, value.position, order)
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
