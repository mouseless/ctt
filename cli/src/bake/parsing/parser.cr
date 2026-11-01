module Bake::Parsing
  module Parser
    # A sheet, raising its first syntax error.
    def self.parse(source : String, file : String) : Syntax::Sheet
      sheet, errors = parse_all(source, file)
      errors.first?.try { |error| raise error }

      sheet
    end

    # A sheet, as much of it as reads, with every syntax error found; a
    # tokenizer error (an unclosed string, say) ends the sheet there.
    def self.parse_all(source : String, file : String) : {Syntax::Sheet, Array(Error)}
      parsers = registry(source, file)
      sheet = parsers.sheet.parse

      {sheet, parsers.errors}
    rescue error : Diagnostics::SheetError
      empty = Syntax::Sheet.new([] of Syntax::AnnotationDefinition, [] of Syntax::Target | Syntax::Import | Syntax::ConfigBlock | Syntax::ExportBlock | Syntax::LayerEntry | Syntax::Source)

      {empty, [error.as(Error)]}
    end

    def self.parse_selector(source : String, file : String) : Syntax::Selector
      registry(source, file).selectors.parse_alone
    end

    private def self.registry(source : String, file : String) : ParserRegistry
      ParserRegistry.new(Tokenizer.new(source, file).tokens)
    end
  end
end
