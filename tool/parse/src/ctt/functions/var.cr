require "./function"

module Ctt::Functions
  struct Var < ReadingFunction
    NAME = "var"

    def mappable? : Bool
      false
    end
  end
end
