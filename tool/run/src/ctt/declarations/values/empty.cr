module Ctt::Declarations::Values
  struct Empty
    def evaluate(context : Functions::Context) : Functions::Result
      Functions::Result.new(JSON::Any.new([] of JSON::Any))
    end

    def given_by(
      declaration : Attributes::ValueDeclaration,
      node : Trees::Node,
      attribute : Attributes::Attribute,
      state : Transforming::RunState,
    ) : JSON::Any?
      declaration.empty_value(attribute)
    end
  end
end
