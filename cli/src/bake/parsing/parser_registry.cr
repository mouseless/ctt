module Bake::Parsing
  class ParserRegistry
    getter cursor : TokenCursor
    getter sheet : SheetParser { SheetParser.new(self) }
    getter defines : DefineParser { DefineParser.new(self) }
    getter configs : ConfigParser { ConfigParser.new(self) }
    getter layers : LayerParser { LayerParser.new(self) }
    getter orders : OrderParser { OrderParser.new(self) }
    getter rules : RuleParser { RuleParser.new(self) }
    getter selectors : SelectorParser { SelectorParser.new(self) }
    getter declarations : DeclarationParser { DeclarationParser.new(self) }

    def initialize(tokens : Array(Token))
      @cursor = TokenCursor.new(tokens)
    end
  end
end
