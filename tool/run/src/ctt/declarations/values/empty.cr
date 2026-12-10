module Ctt::Declarations::Values
  struct Empty
    def evaluate(context : Functions::Context) : Functions::Result
      Functions::Result.new(Trees::Value.new([] of Trees::Value))
    end

    def given_by(
      declaration : Attributes::ValueDeclaration,
      node : Trees::Node,
      attribute : Attributes::Attribute,
      state : Transforming::RunState,
    ) : Trees::Value?
      declaration.empty_value(node, attribute, state)
    end
  end
end
