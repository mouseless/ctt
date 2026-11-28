module Ctt::Declarations
  abstract struct Value
    def evaluate(context : Functions::Context) : Functions::Result
      Functions::Result.new(syntax.to_json_any)
    end

    def given_by(
      step : Attributes::ValueStep,
      node : Trees::Node,
      attribute : Attributes::Attribute,
      state : Transforming::RunState,
    ) : JSON::Any?
      step.written(node, attribute, state)
    end
  end
end
