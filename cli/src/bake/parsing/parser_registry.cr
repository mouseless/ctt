module Bake::Parsing
  class ParserRegistry
    getter cursor : TokenCursor
    getter sheet : SheetParser { SheetParser.new(self) }
    getter defines : DefineParser { DefineParser.new(self) }
    getter configs : ConfigParser { ConfigParser.new(self) }
    getter orders : OrderParser { OrderParser.new(self) }
    getter rules : RuleParser { RuleParser.new(self) }
    getter selectors : SelectorParser { SelectorParser.new(self) }
    getter declarations : DeclarationParser { DeclarationParser.new(self) }
    getter errors = [] of Error

    def initialize(tokens : Array(Token))
      @cursor = TokenCursor.new(tokens)
    end

    # Parses one statement or block; a syntax error in it is kept, and
    # parsing goes on after it, always at least one token further.
    # Checks what's already read; an error in it is kept, and nothing is
    # skipped, since the statement after it is still whole.
    def keeping(&) : Nil
      yield
    rescue error : Diagnostics::SheetError
      @errors << error
    end

    def recovering(&) : Nil
      start = @cursor.index
      yield
    rescue error : Diagnostics::SheetError
      @errors << error
      @cursor.recover
      @cursor.advance if @cursor.index == start
    end
  end
end
