module Ctt::Parsing
  # How parsing goes past a mistake: it keeps every syntax error, warns of
  # what it skips, and starts again at the next statement, so one run
  # reports every mistake.
  class Recovery
    getter errors = [] of Error
    getter warnings = [] of Diagnostics::Diagnostic

    def initialize(@cursor : TokenCursor)
    end

    # A block cttt doesn't build yet, `what` naming it: a warning, and the
    # block is left out, so the rest of the run still runs.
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

    def statements(open : Token, &) : Nil
      @cursor.until_closed(open) { recovering { yield } }
    end

    # What each statement of a `{ ... }` block gives, but those failing.
    def collected(open : Token, & : -> T) : Array(T) forall T
      items = [] of T
      statements(open) { items << yield }

      items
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
