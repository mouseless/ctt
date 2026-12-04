module Ctt::Functions
  struct ReplaceAll
    def converted(text : Ctt::Wording, arguments : Array(String)) : String | Array(String)
      text.replace_all(arguments[0], arguments[1])
    end
  end
end
