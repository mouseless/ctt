module Ctt::Declarations::Values
  struct Empty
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
