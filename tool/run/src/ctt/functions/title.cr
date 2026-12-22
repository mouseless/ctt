module Ctt::Functions
  struct Title
    def converted(text : Ctt::Wording, arguments : Array(String)) : String | Array(String)
      text.title
    end
  end
end
