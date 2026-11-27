require "./function"

module Ctt::Functions
  struct Remove < ListFunction
    NAME = "remove"

    def calls : Enumerable(String)
      {"select", "var"}
    end
  end
end
