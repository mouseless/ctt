require "./function"

module Ctt::Functions
  struct RangeOf < ReadingFunction
    NAME = "range"

    def mappable? : Bool
      false
    end
  end
end
