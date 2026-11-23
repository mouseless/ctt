module Ctt::Parsing
  class Recovery
    getter errors = [] of Error
    getter warnings = [] of Diagnostics::Diagnostic

    def initialize(@cursor : TokenCursor)
    end

    def skipped(at : Position, what : String) : Nil
      @warnings << Diagnostics::Diagnostic.at(
        at,
        Diagnostics::Diagnostic::SEVERITY_WARNING,
        "'#{what}' is not supported yet; skipped",
        code: Diagnostics::NotSupportedError::CODE,
      )
    end

    def unbuilt(&) : Nil
      before = @errors.size
      warned = @warnings.size
      begin
        yield
      ensure
        kept = @errors[before..].reject(Diagnostics::NotSupportedError)
        @errors.truncate(0, before)
        @errors.concat(kept)
        @warnings.truncate(0, warned)
      end
    end

    def keeping(&) : Nil
      yield
    rescue error : Diagnostics::SheetError
      @errors << error
    end

    def statements(open : Token, &) : Nil
      @cursor.until_closed(open) { recovering { yield } }
    end

    def collected(open : Token, & : -> T) : Array(T) forall T
      items = [] of T
      statements(open) { items << yield }

      items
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
