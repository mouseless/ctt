module Ctt::Declarations
  abstract struct Value
    def evaluate(context : Functions::Context) : Functions::Result
      Functions::Result.new(syntax.to_value)
    end

    def given_by(
      declaration : Attributes::ValueDeclaration,
      node : Trees::Node,
      attribute : Attributes::Attribute,
      state : Transforming::RunState,
    ) : Trees::Value?
      declaration.written(node, attribute, state)
    end
  end
end
