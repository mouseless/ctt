require "./text"

module Ctt::Functions
  struct Split < TextFunction
    NAME = "split"

    def splitting? : Bool
      true
    end
  end
end
