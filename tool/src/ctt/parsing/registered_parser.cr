module Ctt::Parsing
  module RegisteredParser
    def initialize(@parsers : ParserRegistry)
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end

    private def recovery : Recovery
      @parsers.recovery
    end
  end
end
