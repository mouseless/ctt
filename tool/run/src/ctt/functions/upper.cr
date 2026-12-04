module Ctt::Functions
  struct Upper
    def converted(text : Ctt::Wording, arguments _arguments : Array(String)) : String | Array(String)
      text.upper
    end
  end
end
