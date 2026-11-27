require "./registered_parser"

module Ctt::Parsing
  class SelectParser
    include RegisteredParser

    def parse(name : Token) : Syntax::Value
      selectors = cursor.parenthesized(name.text) { @parsers.selector_list.parse }

      Syntax::Value.new(Syntax::ValueKind::Call, name.text, name.position, selectors: selectors)
    end
  end
end
