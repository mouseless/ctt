module Bake::Parsing
  module Parser
    def self.parse(source : String, file : String) : Syntax::Sheet
      registry(source, file).sheet.parse
    end

    def self.parse_selector(source : String, file : String) : Syntax::Selector
      registry(source, file).selectors.parse_alone
    end

    private def self.registry(source : String, file : String) : ParserRegistry
      ParserRegistry.new(Tokenizer.new(source, file).tokens)
    end
  end
end
