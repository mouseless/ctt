module Ctt::Functions
  struct Article
    def converted(text : Ctt::Wording, arguments : Array(String)) : String | Array(String)
      text.article
    end
  end
end
