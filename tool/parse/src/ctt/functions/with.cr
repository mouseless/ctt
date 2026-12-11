require "./converting"
require "./positioning"

module Ctt::Functions
  struct With < ConvertingFunction
    include Positioning

    NAME = "with"

    POSITION = 1

    def argument(at : Int32) : Argument
      at == POSITION ? Argument::PLACED : Argument::PLAIN
    end
  end
end
