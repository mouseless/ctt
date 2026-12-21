require "../declarations/checker"

module Ctt::Extensions
  struct ChildNodeChecker < Declarations::Checker
    BLOCK = "a block"

    @attribute : Attributes::Attribute? = nil

    protected setter attribute : Attributes::Attribute?

    def held : {Array(Schemas::NodeType), Attributes::CollectionShape?}?
      held_attribute.try do |attribute|
        children = selectors.schema.node_types(attribute)
        return nil if children.empty?

        {children, attribute.shape}
      end
    end

    private def held_attribute : Attributes::Attribute?
      @attribute || held_attributes.first?
    end

    private def held_attributes : Array(Attributes::Attribute)
      schema = selectors.schema
      found = [] of Attributes::Attribute
      selectors.given_on(rule) do |node_type|
        attribute = node_type.attribute_named(syntax.property)
        found << attribute if attribute && !schema.node_types(attribute).empty? && !found.includes?(attribute)

        nil
      end

      found
    end

    def check(children : Array(Schemas::NodeType)) : Nil
      attributes = held_attributes
      return check_on(children) if attributes.size < 2

      attributes.each do |attribute|
        checker = self
        checker.attribute = attribute
        checker.check_on(selectors.schema.node_types(attribute))
      end
    end

    protected def check_on(children : Array(Schemas::NodeType)) : Nil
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
      refuse_text_alone(children)
      values.each { |each| check_key(each, children) }
      return if syntax.values.all? { |each| entry?(each, children) }
      named = value.kind.name? && selectors.schema.node_type(value.text)
      unless named
        refuse_unnamed
        refuse_short_name
      end
      return if !named && (value.checked_auto? || value.kind.none? || value.kind.empty?)

      shown = named ? value.text.naming.article : value.describe
      raise Attributes::TypeMismatchError.new(value.position, syntax.property, taken(children), shown)
    end

    private def refuse_short_name : Nil
      return unless value.kind.name? && !value.auto?

      keywords = selectors.schema.keywords
      tip = value.text.naming.inline_tip(keywords, full: true)
      raise Schemas::UnknownNodeTypeError.new(value.position, value.text, keywords, tip: tip) unless tip.empty?
    end

    private def refuse_unnamed : Nil
      union = held_attribute.try(&.union) || return
      if value.kind.empty? && held_attribute.try(&.collection.single?)
        union.refused_empty(value.position, syntax.property).try { |error| raise error }
      elsif value.kind.name? && !value.auto?
        union.refused_name(value.position, value.text, selectors.schema.keywords).try { |error| raise error }
      end
    end

    private def refuse_typeless(children : Array(Schemas::NodeType)) : Nil
      union = held_attribute.try(&.union) || return
      return unless value.kind.block? && value.type_name.nil?

      keyword = children.first.keyword
      written = union.block_written(value.auto_built? ? "#{Syntax::Value::WORD_AUTO} #{keyword}" : keyword)
      raise Attributes::TypeMismatchError.new(value.position, syntax.property, taken(children), BLOCK, written: written)
    end

    private def refuse_text_alone(children : Array(Schemas::NodeType)) : Nil
      union = held_attribute.try(&.union) || return
      text = values.find { |each| each.kind.text? && each.type_name.nil? } || return
      return if Attributes::DataType.takes?(union.value_types, text.syntax.to_value)

      keyed = union.keyed_type(selectors.schema)
      tip = keyed.try { |child| Attributes::TypeMismatchError.key_tip(text.text, child.keyword) }
      raise Attributes::TypeMismatchError.new(text.position, syntax.property, taken(children), text.describe, tip: tip)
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
          type.text.naming.shown_node,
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
