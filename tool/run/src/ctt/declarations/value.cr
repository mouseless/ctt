module Ctt::Declarations
  abstract struct Value
    def evaluate(context : Functions::Context) : Functions::Result
      Functions::Result.new(syntax.to_json_any)
    end

    def given_by(
      declaration : Attributes::ValueDeclaration,
      node : Trees::Node,
      attribute : Attributes::Attribute,
      state : Transforming::RunState,
    ) : JSON::Any?
      declaration.written(node, attribute, state)
    end
  end
end
