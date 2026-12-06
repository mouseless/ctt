module Ctt::Declarations::Values
  struct None
    def evaluate(context : Functions::Context) : Functions::Result
      Functions::Result.new
    end

    def given_by(
      declaration : Attributes::ValueDeclaration,
      node : Trees::Node,
      attribute : Attributes::Attribute,
      state : Transforming::RunState,
    ) : Trees::Value?
      declaration.removal(node, attribute, state)
    end
  end
end
