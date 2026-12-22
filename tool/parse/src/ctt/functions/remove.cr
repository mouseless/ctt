require "./function"

module Ctt::Functions
  struct Remove < ListFunction
    NAME = "remove"

    def argument(at : Int32) : Argument
      Argument::BY_ID
    end
  end
end
