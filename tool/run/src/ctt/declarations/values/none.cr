module Ctt::Declarations::Values
  struct None
    def evaluate(context : Functions::Context) : Functions::Result
      Functions::Result.new
    end

    def given_by(
      step : Attributes::ValueStep,
      node : Trees::Node,
      attribute : Attributes::Attribute,
      state : Transforming::RunState,
    ) : JSON::Any?
      step.removal(node, attribute, state)
    end
  end
end
