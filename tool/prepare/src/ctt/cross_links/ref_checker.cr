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

      pointed = attribute.pointing.not_nil!.keyword
      checking = Functions::Checking.new(node_type, selectors, syntax.place)
      if function = value.checked_list
        return function.check(syntax, value, attribute, checking)
      end

      if value.kind.call?
        Functions.check(value, checking)
        given = value.given(checking) || return

        held = attribute.held_keywords
        if given.or_node.try { |keyword| keyword == Functions::Given::NODE || held.includes?(keyword) }
          return given.value_or_warn(value, syntax.property, selectors)
        end

        shown = given.shown_item if given.values
        shown ||= given.shown_misfit_item(held, [] of Attributes::DataType) || return

        raise Attributes::TypeMismatchError.new(value.position, syntax.property, [pointed], shown)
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
