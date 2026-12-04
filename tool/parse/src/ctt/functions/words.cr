require "./text"

module Ctt::Functions
  struct Words < TextFunction
    NAME = "words"

    def splitting? : Bool
      true
    end
  end
end
