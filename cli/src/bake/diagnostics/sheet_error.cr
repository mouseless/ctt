require "../error"

module Bake::Diagnostics
  class SheetError < Error
    getter position : Position

    def initialize(@position : Position, problem : String, hint : NextStep? = nil)
      super(Diagnostic.at(position, Diagnostic::ERROR, problem, hint))
    end
  end
end
