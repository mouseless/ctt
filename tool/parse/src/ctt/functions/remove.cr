require "./function"

module Ctt::Functions
  struct Remove < ListFunction
    NAME = "remove"

    def calls : Enumerable(String)
      DESIGNED.reject { |name| EDITING.includes?(name) }
    end

    def argument(at : Int32) : Argument
      Argument::BY_ID
    end
  end
end
