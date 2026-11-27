module Ctt::CrossLinks
  struct RefChecker
    getter declaration : Syntax::Declaration
    getter value : Declarations::Value
    getter selectors : Selectors::SelectorChecker

    def initialize(
      @declaration : Syntax::Declaration,
      @value : Declarations::Value,
      @selectors : Selectors::SelectorChecker,
    )
    end

    def check(node_type : Schemas::NodeType, attribute : Attributes::Attribute, auto : Bool) : Nil
      if value.kind.empty? && attribute.collection.single?
        raise Attributes::NoEmptyValueError.new(value.position, declaration.property, RefStep::TYPE)
      end
      return if auto || value.kind.null? || value.kind.empty?

      pointed = attribute.node_type.not_nil!.naming.kebab
      checking = Functions::Checking.new(node_type, selectors)
      if function = Functions.checked_list(value.syntax)
        return function.check(declaration, value, attribute.collection.single? ? nil : [pointed], checking, nodes: true)
      end

      if value.kind.call?
        Functions.check(value, checking)
        given = Functions.given(value.syntax, checking) || return

        return given.check_ref(declaration, value.syntax, pointed)
      end

      raise Attributes::TypeMismatchError.new(
        value.position,
        declaration.property,
        [pointed],
        value.describe,
      )
    end
  end
end
