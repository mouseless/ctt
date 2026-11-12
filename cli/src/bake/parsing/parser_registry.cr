module Bake::Parsing
  class ParserRegistry
    getter cursor : TokenCursor
    getter sheet : SheetParser { SheetParser.new(self) }
    getter require : RequireParser { RequireParser.new(self) }
    getter config : ConfigParser { ConfigParser.new(self) }
    getter import : ImportParser { ImportParser.new(self) }
    getter export : ExportParser { ExportParser.new(self) }
    getter layer : LayerParser { LayerParser.new(self) }
    getter schema : SchemaParser { SchemaParser.new(self) }
    getter schema_block : SchemaBlockParser { SchemaBlockParser.new(self) }
    getter tree : TreeParser { TreeParser.new(self) }
    getter rules : RulesParser { RulesParser.new(self) }
    getter rule : RuleParser { RuleParser.new(self) }
    getter block : BlockParser { BlockParser.new(self) }
    getter selector_list : SelectorListParser { SelectorListParser.new(self) }
    getter subtype_selector : SubtypeSelectorParser { SubtypeSelectorParser.new(self) }
    getter attribute_selector : AttributeSelectorParser { AttributeSelectorParser.new(self) }
    getter declaration : DeclarationParser { DeclarationParser.new(self) }
    getter value : ValueParser { ValueParser.new(self) }
    getter select : SelectParser { SelectParser.new(self) }
    getter errors = [] of Error
    getter warnings = [] of Diagnostics::Diagnostic

    def initialize(tokens : Array(Token))
      @cursor = TokenCursor.new(tokens)
    end

    # A block bake doesn't build yet, `what` naming it: a warning, and the
    # block is left out, so the rest of the run still bakes.
    def skipped(at : Position, what : String) : Nil
      @warnings << Diagnostics::Diagnostic.at(
        at,
        Diagnostics::Diagnostic::WARNING,
        "'#{what}' is not supported yet; skipped",
        code: Diagnostics::NotSupportedError::CODE,
      )
    end

    # Runs the block, dropping the "not supported yet" errors it raises: what
    # a skipped block holds has its one warning.
    def unbuilt(&) : Nil
      before = @errors.size
      begin
        yield
      ensure
        kept = @errors[before..].reject(Diagnostics::NotSupportedError)
        @errors.truncate(0, before)
        @errors.concat(kept)
      end
    end

    # Checks what's already read; an error in it is kept, and nothing is
    # skipped, since the statement after it is still whole.
    def keeping(&) : Nil
      yield
    rescue error : Diagnostics::SheetError
      @errors << error
    end

    # Parses one statement or block; a syntax error in it is kept, and
    # parsing goes on after it, always at least one token further.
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
