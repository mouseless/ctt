require "../error"

module Bake::Diagnostics
  class SheetError < Error
    getter position : Position

    def initialize(@position : Position, problem : String)
      super(Diagnostic.at(position, Diagnostic::ERROR, problem))
    end
  end
end
