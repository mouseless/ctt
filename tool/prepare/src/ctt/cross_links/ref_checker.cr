module Ctt::CrossLinks
  struct RefChecker
    getter syntax : Syntax::Declaration
    getter value : Declarations::Value
    getter selectors : Selectors::SelectorChecker

    def initialize(
      @syntax : Syntax::Declaration,
      @value : Declarations::Value,
      @selectors : Selectors::SelectorChecker,
    )
    end

    def check(node_type : Schemas::NodeType, attribute : Attributes::Attribute, auto : Bool) : Nil
      if value.kind.empty? && attribute.collection.single?
        type = attribute.relation ? RefDeclaration::RELATION : RefDeclaration::TYPE
        raise Attributes::NoEmptyValueError.new(value.position, syntax.property, type.naming.article)
      end
      return if auto || value.kind.none? || value.kind.empty?

      pointed = attribute.pointed.not_nil!.naming.kebab
      checking = Functions::Checking.new(node_type, selectors, syntax.place)
      if function = value.checked_list
        return function.check(syntax, value, attribute, checking)
      end

      if value.kind.call?
        Functions.check(value, checking)
        given = value.given(checking) || return

        if given.or_node.try { |keyword| keyword == pointed || keyword == Functions::Given::NODE }
          return given.value_or_warn(value, syntax.property, selectors)
        end

        return given.check_ref(syntax, value, pointed, !selectors.schema.node_type(pointed).nil?)
      end

      raise Attributes::TypeMismatchError.new(
        value.position,
        syntax.property,
        [pointed],
        value.describe,
      )
    end
  end
end
