module Ctt::Parsing
  class ParserRegistry
    getter cursor : TokenCursor
    getter sheet : SheetParser { SheetParser.new(self) }
    getter require : RequireParser { RequireParser.new(self) }
    getter config : ConfigParser { ConfigParser.new(self) }
    getter import : ImportParser { ImportParser.new(self) }
    getter export : ExportParser { ExportParser.new(self) }
    getter options : OptionsParser { OptionsParser.new(self) }
    getter layer : LayerParser { LayerParser.new(self) }
    getter schema : SchemaParser { SchemaParser.new(self) }
    getter schema_block : SchemaBlockParser { SchemaBlockParser.new(self) }
    getter tree : TreeParser { TreeParser.new(self) }
    getter rules : RulesParser { RulesParser.new(self) }
    getter tree_rules : TreeRulesParser { TreeRulesParser.new(self) }
    getter rule : RuleParser { RuleParser.new(self) }
    getter block : BlockParser { BlockParser.new(self) }
    getter selector_list : SelectorListParser { SelectorListParser.new(self) }
    getter subtype_selector : SubtypeSelectorParser { SubtypeSelectorParser.new(self) }
    getter attribute_selector : AttributeSelectorParser { AttributeSelectorParser.new(self) }
    getter declaration : DeclarationParser { DeclarationParser.new(self) }
    getter value : ValueParser { ValueParser.new(self) }
    getter select : SelectParser { SelectParser.new(self) }
    getter token : TokenParser { TokenParser.new(self) }
    getter trees : TreesParser { TreesParser.new(self) }
    getter recovery : Recovery

    def initialize(tokens : Array(Token))
      @cursor = TokenCursor.new(tokens)
      @recovery = Recovery.new(@cursor)
    end
  end
end
