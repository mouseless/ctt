module Ctt::Functions
  struct Pascal
    def converted(text : Ctt::Wording, arguments _arguments : Array(String)) : String | Array(String)
      text.pascal
    end
  end
end
