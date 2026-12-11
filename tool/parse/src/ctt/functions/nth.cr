require "./function"

module Ctt::Functions
  struct Nth < ReadingFunction
    NAME     = "nth"
    POSITION = 1

    def argument(at : Int32) : Argument
      at == POSITION ? Argument::COUNTED : Argument::PLAIN
    end
  end
end
