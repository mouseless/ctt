require "./adding"
require "./positioning"

module Ctt::Functions
  struct Insert < AddingFunction
    include Positioning

    NAME = "insert"

    POSITION = 0

    def argument(at : Int32) : Argument
      at == POSITION ? Argument::PLACED_BY_ID : Argument::PLAIN
    end

    def added_from : Int32
      POSITION + 1
    end
  end
end
