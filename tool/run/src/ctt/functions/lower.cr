module Ctt::Functions
  struct Lower
    def converted(text : Ctt::Wording, arguments _arguments : Array(String)) : String | Array(String)
      text.lower
    end
  end
end
