require "./function"

module Ctt::Functions
  struct Append < ListFunction
    NAME = "append"

    def calls : Enumerable(String)
      DESIGNED.reject { |name| EDITING.includes?(name) }
    end
  end
end
