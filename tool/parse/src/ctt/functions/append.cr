require "./function"

module Ctt::Functions
  struct Append < ListFunction
    NAME = "append"

    def calls : Enumerable(String)
      {"var"}
    end
  end
end
