module Ctt::Declarations::Values
  struct Block
    def evaluate(context : Functions::Context) : Functions::Result
      Functions::Result.new(Trees::NONE)
    end
  end
end
