module Ctt::Parsing
  struct Parser
    def initialize(@source : String, @file : String)
    end

    def parse : Syntax::Sheet
      sheet, errors = parse_all
      errors.first?.try { |error| raise error }

      sheet
    end

    def parse_all : {Syntax::Sheet, Array(Error)}
      tokenizer = Tokenizer.new(@source, @file)
      parsers = ParserRegistry.new(tokenizer.tokens)
      sheet = parsers.sheet.parse
      found = parsers.recovery.errors + tokenizer.escape_errors
      ended = tokenizer.ended || return {sheet, in_order(found)}

      before = found.reject { |error| error.is_a?(UnclosedError) || !before?(error, ended.position) }

      {sheet, in_order(before) + [ended.as(Error)]}
    rescue error : Diagnostics::SheetError
      empty = Syntax::Sheet.new([] of Syntax::Item)

      {empty, [error.as(Error)]}
    end

    private def in_order(errors : Array(Error)) : Array(Error)
      errors.each_with_index.to_a.sort_by! { |error, index| {line(error), index} }.map(&.[0])
    end

    private def before?(error : Error, at : Position) : Bool
      line(error) < {at.line, at.column}
    end

    private def line(error : Error) : {Int32, Int32}
      {error.diagnostic.line || 0, error.diagnostic.column || 0}
    end
  end
end
