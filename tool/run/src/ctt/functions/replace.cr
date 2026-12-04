module Ctt::Functions
  struct Replace
    def converted(text : Ctt::Wording, arguments : Array(String)) : String | Array(String)
      text.replace(arguments[0], arguments[1])
    end
  end
end
