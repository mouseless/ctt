module Ctt::Functions
  struct Kebab
    def converted(text : Ctt::Wording, arguments _arguments : Array(String)) : String | Array(String)
      text.kebab
    end
  end
end
