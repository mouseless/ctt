require "../declarations/checker"

module Ctt::Extensions
  struct ChildNodeChecker < Declarations::Checker
    SEVERAL_KEYS = "a key call giving several texts"

    def held : {Schemas::NodeType, Bool}?
      held_attribute.try do |attribute|
        child = selectors.schema.node_type(attribute) || return nil
        {child, !attribute.collection.single?}
      end
    end

    private def held_attribute : Attributes::Attribute?
      schema = selectors.schema
      selectors.given_on(rule) do |node_type|
        attribute = node_type.attribute_named(declaration.property) || next
        next unless attribute.attribute_type.node_type?

        attribute if schema.node_type(attribute)
      end
    end

    def check(child : Schemas::NodeType) : Nil
      check_value(child)
      check_keys
    end

    private def check_value(child : Schemas::NodeType) : Nil
      named = rule.selectors.first?.try { |selector| selectors.named_type_of(selector) }
      checking = calls(named)
      if value.reading
        Functions.check(value, checking)
        given = value.given(checking)
        given ||= Functions::Given.text if value.text == Functions::Var::NAME
        return if given.nil? && checking.read_tree

        check_child_nodes(value, child, given)

        return check_key(value, child)
      end

      if value.kind.call?
        function = value.checked_list || Functions.unbuilt(value)
        if function.is_a?(Functions::Remove) && checking.read_tree && Functions::Remove.finds?(value)
          raise FillOutsideMapError.new(value.position, declaration.property, value.text, removes: true)
        end

        return function.check(declaration, value, held_attribute.not_nil!, checking)
      end

      values.each { |each| check_key(each, child) }
      return if declaration.values.all? { |each| entry?(each, child) }
      return if value.checked_auto? || value.kind.null? || value.kind.empty?

      raise Attributes::TypeMismatchError.new(
        value.position,
        declaration.property,
        [child.keyword],
        value.describe,
      )
    end

    private def entry?(value : Syntax::Value, child : Schemas::NodeType) : Bool
      return value.type_name.try(&.text) == child.keyword if value.kind.entry?

      value.kind.block? || value.kind.text? || (value.kind.name? && value.text == child.keyword)
    end

    private def check_key(value : Declarations::Value, child : Schemas::NodeType) : Nil
      value.type_name.try do |type|
        next if type.text == child.keyword

        raise Attributes::TypeMismatchError.new(
          type.position,
          declaration.property,
          [child.keyword],
          type.text.naming.article,
        )
      end

      key = ChildNodeStep.key_of(value) || return
      return if child.id_attribute_key

      raise Trees::GeneratedIdError.new(key.position, child.keyword, key.kind.call? ? key.to_s : key.text)
    end

    private def check_keys : Nil
      values.each do |value|
        key = value.key || next
        next unless key.kind.call?

        rule.selectors.each do |selector|
          Functions.check(key, calls(selectors.named_type_of(selector)))
        end
      end
    end

    private def check_child_nodes(
      call : Declarations::Value,
      child : Schemas::NodeType,
      given : Functions::Given?,
    ) : Nil
      if given.nil? || given.reaches_nodes?
        raise FillOutsideMapError.new(call.position, declaration.property, call.text)
      end
      raise Diagnostics::NotSupportedError.new(call.position, SEVERAL_KEYS) if given.shape.list?
    end
  end
end
