module Ctt::Functions
  struct Article
    def converted(text : Ctt::Wording, arguments _arguments : Array(String)) : String | Array(String)
      text.article
    end
  end
end
