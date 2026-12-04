module Ctt::Functions
  struct Words
    def converted(text : Ctt::Wording, arguments _arguments : Array(String)) : String | Array(String)
      text.words
    end
  end
end
