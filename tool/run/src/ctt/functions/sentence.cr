module Ctt::Functions
  struct Sentence
    def converted(text : Ctt::Wording, arguments _arguments : Array(String)) : String | Array(String)
      text.sentence
    end
  end
end
