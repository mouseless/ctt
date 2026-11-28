module Ctt::Declarations::Values
  struct Block
    def evaluate(context : Functions::Context) : Functions::Result
      Functions::Result.new(JSON::Any.new(nil))
    end
  end
end
