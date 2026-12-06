module Ctt::Declarations::Values
  struct Auto
    def given_by(
      declaration : Attributes::ValueDeclaration,
      node : Trees::Node,
      attribute : Attributes::Attribute,
      state : Transforming::RunState,
    ) : Trees::Value?
      declaration.auto_value(node, attribute, state)
    end
  end
end
