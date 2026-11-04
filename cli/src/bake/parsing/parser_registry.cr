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
    getter warnings = [] of Diagnostics::Diagnostic
    # Inside a compose target, where `::name` is a slot; not built yet.
    getter? composing = false

    def initialize(tokens : Array(Token))
      @cursor = TokenCursor.new(tokens)
    end

    # Parses a target's rules, knowing whether it composes.
    def composing(flag : Bool, &) : Nil
      @composing = flag
      yield
    ensure
      @composing = false
    end

    # A block bake doesn't build yet, `what` naming it: a warning, and the
    # block is left out, so the rest of the run still bakes.
    def skipped(at : Position, what : String) : Nil
      @warnings << Diagnostics::Diagnostic.at(at, Diagnostics::Diagnostic::WARNING, "'#{what}' is not supported yet; skipped")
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
