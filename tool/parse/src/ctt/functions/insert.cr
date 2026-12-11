require "./adding"
require "./positioning"

module Ctt::Functions
  struct Insert < AddingFunction
    include Positioning

    NAME = "insert"

    POSITION = 0

    def position?(at : Int32) : Bool
      at == POSITION
    end

    def added_from : Int32
      POSITION + 1
    end
  end
end
