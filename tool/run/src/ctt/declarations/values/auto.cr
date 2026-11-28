module Ctt::Declarations::Values
  struct Auto
    def given_by(
      step : Attributes::ValueStep,
      node : Trees::Node,
      attribute : Attributes::Attribute,
      state : Transforming::RunState,
    ) : JSON::Any?
      step.auto_value(node, attribute, state)
    end
  end
end
