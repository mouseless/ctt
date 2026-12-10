require "../declarations/checker"

module Ctt::Extensions
  struct ChildNodeChecker < Declarations::Checker
    BLOCK = "a block"

    def held : {Array(Schemas::NodeType), Bool}?
      held_attribute.try do |attribute|
        children = selectors.schema.node_types(attribute)
        return nil if children.empty?

        {children, !attribute.collection.single?}
      end
    end

    def value_given? : Bool
      attribute = union_attribute || return false
      union = attribute.union.not_nil!
      return marks_split?(union) if attribute.collection.list?
      return false unless attribute.collection.single?

      union.kind.value_given?(value, selectors.schema)
    end

    private def marks_split?(union : Attributes::UnionType) : Bool
      return false unless union.node_types.empty? && union.marks_or_values?
      return false if value.list || value.auto? || value.kind.none? || value.kind.empty?

      !marks_take?
    end

    def marks_take? : Bool
      union = union_attribute.try(&.union) || return false
      named = rule.selectors.first?.try { |selector| selectors.named_type_of(selector) }
      checking = calls(named)

      syntax.values.all? do |each|
        given = Declarations::Value.of(each).given(checking).try(&.values) || next false

        union.marks_take?(Attributes::DataType.flat(given))
      end
    end

    def configures? : Bool
      held_attribute.try(&.union).try(&.kind.configures?(value)) || false
    end

    def items : {Array(Syntax::Value), Array(Syntax::Value)}
      attribute = held_attribute
      kind = attribute.try(&.union).try(&.kind) unless attribute.try(&.collection.single?)
      return {[] of Syntax::Value, syntax.values} unless kind

      syntax.values.partition { |each| kind.item_given?(Declarations::Value.of(each), selectors.schema) }
    end

    private def union_attribute : Attributes::Attribute?
      selectors.given_on(rule) do |node_type|
        attribute = node_type.attribute_named(syntax.property) || next

        attribute if attribute.union
      end
    end

    private def held_attribute : Attributes::Attribute?
      schema = selectors.schema
      selectors.given_on(rule) do |node_type|
        attribute = node_type.attribute_named(syntax.property) || next

        attribute unless schema.node_types(attribute).empty?
      end
    end

    def check(children : Array(Schemas::NodeType)) : Nil
      check_value(children)
      check_keys
    end

    private def check_value(children : Array(Schemas::NodeType)) : Nil
      named = rule.selectors.first?.try { |selector| selectors.named_type_of(selector) }
      checking = calls(named)
      if value.reading
        Functions.check(value, checking)
        given = value.given(checking)
        given ||= Functions::Given.text if value.text == Functions::Var::NAME
        return if given.nil? && checking.read_tree

        check_child_nodes(value, children, given)

        return check_key(value, children)
      end

      if value.kind.call?
        function = value.checked_list || Functions.unbuilt(value)
        if function.is_a?(Functions::Remove) && checking.read_tree && Functions::Remove.finds?(value)
          raise FillOutsideMapError.new(value.position, syntax.property, value.text, removes: true)
        end

        function.check(syntax, value, held_attribute.not_nil!, checking)
        return unless checking.read_tree && function.is_a?(Functions::ListFunction)

        raise FillOutsideMapError.new(value.position, syntax.property, "#{value.text}()", changes: true)
      end

      refuse_typeless(children)
      values.each { |each| check_key(each, children) }
      return if syntax.values.all? { |each| entry?(each, children) }
      named = value.kind.name? && selectors.schema.node_type(value.text)
      return if !named && (value.checked_auto? || value.kind.none? || value.kind.empty?)

      shown = named ? value.text.naming.article : value.describe
      raise Attributes::TypeMismatchError.new(value.position, syntax.property, taken(children), shown)
    end

    private def refuse_typeless(children : Array(Schemas::NodeType)) : Nil
      return unless held_attribute.try(&.union) && value.kind.block? && value.type_name.nil?

      written = "#{children.first.keyword} { ... }"
      raise Attributes::TypeMismatchError.new(value.position, syntax.property, taken(children), BLOCK, written: written)
    end

    private def taken(children : Array(Schemas::NodeType)) : Attributes::Taken
      union = held_attribute.try(&.union) || return children.map(&.keyword)

      [union] of Attributes::DataType
    end

    private def entry?(value : Syntax::Value, children : Array(Schemas::NodeType)) : Bool
      return true if value.kind.block? || value.kind.text?

      named = value.named_type || return false
      children.any? { |child| named.text == child.keyword }
    end

    private def check_key(value : Declarations::Value, children : Array(Schemas::NodeType)) : Nil
      named = value.type_name.try do |type|
        children.find { |child| child.keyword == type.text } || raise Attributes::TypeMismatchError.new(
          type.position,
          syntax.property,
          taken(children),
          type.text.naming.article,
        )
      end

      key = ChildNodeDeclaration.key_of(value) || return
      child = named || children.first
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
      children : Array(Schemas::NodeType),
      given : Functions::Given?,
    ) : Nil
      if given.nil? || given.reaches_nodes?
        raise FillOutsideMapError.new(call.position, syntax.property, call.text)
      end
      json = given.values.try(&.find(&.json?)) || return

      raise Attributes::TypeMismatchError.new(call.position, syntax.property, children.map(&.keyword), json.shown)
    end
  end
end
