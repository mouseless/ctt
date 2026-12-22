module Ctt::Functions
  struct Constant
    def converted(text : Ctt::Wording, arguments : Array(String)) : String | Array(String)
      text.constant
    end
  end
end
