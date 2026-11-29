module Ctt::Declarations::Values
  struct Empty
    def evaluate(context : Functions::Context) : Functions::Result
      Functions::Result.new(JSON::Any.new([] of JSON::Any))
    end

    def given_by(
      step : Attributes::ValueStep,
      node : Trees::Node,
      attribute : Attributes::Attribute,
      state : Transforming::RunState,
    ) : JSON::Any?
      step.empty_value(attribute)
    end
  end
end
