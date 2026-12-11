require "./converting"
require "./positioning"

module Ctt::Functions
  struct With < ConvertingFunction
    include Positioning

    NAME = "with"

    POSITION = 1

    def position?(at : Int32) : Bool
      at == POSITION
    end
  end
end
