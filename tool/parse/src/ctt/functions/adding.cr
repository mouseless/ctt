require "./function"

module Ctt::Functions
  abstract struct AddingFunction < ListFunction
    def calls : Enumerable(String)
      DESIGNED.reject { |name| EDITING.includes?(name) }
    end
  end
end
