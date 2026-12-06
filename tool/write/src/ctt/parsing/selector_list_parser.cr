module Ctt::Parsing
  class SelectorListParser
    def parse_alone : Syntax::Selector
      @custom_places = true
      selector = parse_complex_selector.scoped.at_top
      raise AfterSelectorError.new(cursor.current.position, cursor.describe(cursor.current)) unless cursor.at_end?

      selector
    end
  end
end
