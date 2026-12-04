require "./converting"

module Ctt::Functions
  abstract struct TextFunction < ConvertingFunction
    def splitting? : Bool
      false
    end
  end
end
