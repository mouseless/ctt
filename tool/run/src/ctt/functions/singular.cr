module Ctt::Functions
  struct Singular
    def converted(text : Ctt::Wording, arguments _arguments : Array(String)) : String | Array(String)
      text.singular
    end
  end
end
