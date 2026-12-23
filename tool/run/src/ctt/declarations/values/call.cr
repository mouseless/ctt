module Ctt::Declarations::Values
  class Call
    def evaluate(context : Functions::Context) : Functions::Result
      function.try(&.evaluate(self, context)) || Functions::Result.new(Trees::NONE)
    end
  end
end
