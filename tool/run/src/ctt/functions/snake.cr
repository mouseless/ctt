module Ctt::Functions
  struct Snake
    def converted(text : Ctt::Wording, arguments _arguments : Array(String)) : String | Array(String)
      text.snake
    end
  end
end
