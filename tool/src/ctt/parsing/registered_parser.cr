module Ctt::Parsing
  # A parser the registry holds: the parsers share one cursor and find
  # each other through the registry.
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
