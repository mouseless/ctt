require "./registered_parser"

module Ctt::Parsing
  # `<select>`, `select(child.marked, child.other)`: a selector list, not
  # values.
  class SelectParser
    include RegisteredParser

    # From after its name.
    def parse(name : Token) : Syntax::Value
      selectors = cursor.parenthesized(name.text) { @parsers.selector_list.parse }

      Syntax::Value.new(Syntax::ValueKind::Call, name.text, name.position, selectors: selectors)
    end
  end
end
