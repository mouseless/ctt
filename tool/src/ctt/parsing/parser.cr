module Ctt::Parsing
  module Parser
    def self.parse(source : String, file : String) : Syntax::Sheet
      sheet, errors = parse_all(source, file)
      errors.first?.try { |error| raise error }

      sheet
    end

    def self.parse_all(source : String, file : String) : {Syntax::Sheet, Array(Error)}
      tokenizer = Tokenizer.new(source, file)
      parsers = ParserRegistry.new(tokenizer.tokens)
      sheet = parsers.sheet.parse
      ended = tokenizer.ended || return {sheet, in_order(parsers.recovery.errors)}

      before = parsers.recovery.errors.reject { |error| error.is_a?(UnclosedError) || !before?(error, ended.position) }

      {sheet, in_order(before) + [ended.as(Error)]}
    rescue error : Diagnostics::SheetError
      empty = Syntax::Sheet.new([] of Syntax::Item)

      {empty, [error.as(Error)]}
    end

    def self.parse_selector(source : String, file : String) : Syntax::Selector
      tokenizer = Tokenizer.new(source, file)
      parsers = ParserRegistry.new(tokenizer.tokens)
      tokenizer.ended.try { |error| raise error }

      parsers.selector_list.parse_alone
    end

    private def self.in_order(errors : Array(Error)) : Array(Error)
      errors.each_with_index.to_a.sort_by! { |error, index| {line(error), index} }.map(&.[0])
    end

    private def self.before?(error : Error, at : Position) : Bool
      line(error) < {at.line, at.column}
    end

    private def self.line(error : Error) : {Int32, Int32}
      {error.diagnostic.line || 0, error.diagnostic.column || 0}
    end
  end
end
