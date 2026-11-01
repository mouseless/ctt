require "../error"

module Bake::Diagnostics
  class SheetError < Error
    getter position : Position

    def initialize(@position : Position, problem : String, hint : NextStep? = nil)
      super(Diagnostic.at(position, Diagnostic::ERROR, problem, hint))
    end

    # The same error, with a next step to try.
    def with_hint(hint : NextStep) : SheetError
      SheetError.new(position, diagnostic.problem, hint)
    end
  end
end
