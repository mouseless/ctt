require "./error"

module Bake
  class SheetError < Error
    getter position : Position

    def initialize(@position : Position, problem : String)
      super("#{position}: error: #{problem}")
    end
  end
end
