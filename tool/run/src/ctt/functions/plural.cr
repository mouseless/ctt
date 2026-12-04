module Ctt::Functions
  struct Plural
    def converted(text : Ctt::Wording, arguments _arguments : Array(String)) : String | Array(String)
      text.plural
    end
  end
end
