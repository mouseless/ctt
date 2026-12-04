module Ctt::Functions
  struct Split
    def converted(text : Ctt::Wording, arguments : Array(String)) : String | Array(String)
      text.split(arguments[0])
    end
  end
end
