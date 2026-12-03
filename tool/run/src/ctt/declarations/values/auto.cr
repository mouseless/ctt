module Ctt::Declarations::Values
  struct Auto
    def given_by(
      declaration : Attributes::ValueDeclaration,
      node : Trees::Node,
      attribute : Attributes::Attribute,
      state : Transforming::RunState,
    ) : JSON::Any?
      declaration.auto_value(node, attribute, state)
    end
  end
end
