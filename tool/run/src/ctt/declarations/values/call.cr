module Ctt::Declarations::Values
  struct Call
    def evaluate(context : Functions::Context) : Functions::Result
      function.try(&.evaluate(self, context)) || Functions::Result.new(JSON::Any.new(nil))
    end
  end
end
