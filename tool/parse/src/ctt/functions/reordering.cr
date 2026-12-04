require "./function"

module Ctt::Functions
  abstract struct ReorderingFunction < ListFunction
    def calls : Enumerable(String)
      DESIGNED
    end
  end
end
