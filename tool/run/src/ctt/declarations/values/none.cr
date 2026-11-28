module Ctt::Declarations::Values
  struct None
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
