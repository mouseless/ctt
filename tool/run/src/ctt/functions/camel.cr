module Ctt::Functions
  struct Camel
    def converted(text : Ctt::Wording, arguments _arguments : Array(String)) : String | Array(String)
      text.camel
    end
  end
end
