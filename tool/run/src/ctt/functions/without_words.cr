module Ctt::Functions
  struct WithoutWords
    def converted(text : Ctt::Wording, arguments : Array(String)) : String | Array(String)
      text.without_words(arguments)
    end
  end
end
