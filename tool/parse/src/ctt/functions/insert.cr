require "./converting"
require "./positioning"

module Ctt::Functions
  struct Insert < ConvertingFunction
    include Positioning

    NAME = "insert"

    POSITION = 1
  end
end
