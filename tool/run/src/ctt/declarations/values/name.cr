module Ctt::Declarations::Values
  struct Name
    def evaluate(context : Functions::Context) : Functions::Result
      Functions::Result.new(Trees::Value.new(context.spelled(syntax)))
    end
  end
end
