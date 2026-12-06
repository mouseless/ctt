require "../declarations/checker"

module Ctt::Attributes
  struct ValueChecker < Declarations::Checker
    def check : Nil
      block_on_data if syntax.value.kind.block? && declared_anywhere?
      check_names
      edited = selectors.schema.id?(syntax.property)
      rule.selectors.each do |selector|
        node_type = selectors.named_type_of(selector)
        raise Trees::IdEditedError.new(syntax.position, syntax.property) if edited && node_type.nil?

        node_types_given(node_type).each do |given, attribute|
          check_attribute(given, attribute, node_type && given)
        end
      end
    end

    private def declared_anywhere? : Bool
      selectors.schema.node_types_and_root.any?(&.attribute_named(syntax.property))
    end

    private def block_on_data : NoReturn
      value = syntax.value
      types = selectors.given_on(rule) { |given| data_types(given, syntax.property) }
      raise Diagnostics::NotSupportedError.new(value.position, value.text) unless types

      raise TypeMismatchError.new(value.position, syntax.property, types, "a node")
    end

    private def data_types(node_type : Schemas::NodeType, name : String) : Array(String)?
      attribute = node_type.attribute_named(name) || return nil

      names = attribute.type_names
      names unless attribute.attribute_type.ref? || names.empty?
    end

    private def node_types_given(node_type : Schemas::NodeType?) : Array({Schemas::NodeType, Attribute})
      unless node_type
        node_types = selectors.schema.node_types.values

        return node_types.compact_map do |any|
          any.attribute_named(syntax.property).try { |attribute| {any, attribute} }
        end
      end

      node_type.check_name(syntax.property, syntax.position)
      attribute = node_type.attribute_named(syntax.property, syntax.exact) || raise UnknownAttributeError.new(
        syntax.position,
        node_type.keyword,
        syntax.property,
        node_type.attribute_names,
      )

      [{node_type, attribute}]
    end

    private def check_attribute(
      node_type : Schemas::NodeType,
      attribute : Attribute,
      named : Schemas::NodeType?,
    ) : Nil
      edited = selectors.schema.id?(syntax.property)
      raise Trees::IdEditedError.new(syntax.position, syntax.property) if edited

      auto = value.checked_auto?
      if null = value.null_argument
        raise Declarations::UnquotedTextError.new(null.position, null.text) unless value.null?

        raise TypeMismatchError.new(null.position, attribute.key, attribute.type_names, Syntax::Value::WORD_NULL)
      end

      if attribute.attribute_type.ref?
        return CrossLinks::RefChecker.new(syntax, value, selectors).check(node_type, attribute, auto)
      end

      checking = calls(named, syntax.place)
      values.skip(1).select(&.kind.call?).each do |listed|
        Functions.check(listed, checking)
        check_call(listed, node_type, attribute) if listed.reading
      end
      if value.reading
        Functions.check(value, checking)
        check_call(value, node_type, attribute)
      elsif value.kind.call?
        function = value.checked_list || Functions.unbuilt(value)
        if function.is_a?(Functions::Remove) && checking.read_tree && Functions::Remove.finds?(value)
          raise Extensions::FillOutsideMapError.new(value.position, syntax.property, value.text, values: true)
        end

        function.check(syntax, value, attribute, checking)
      end
      return if value.list.is_a?(Functions::ReorderingFunction)
      return if value.list.is_a?(Functions::Remove) && attribute.collection.hash?

      if attribute.collection.hash?
        loose = auto || syntax.place.try(&.loose)
        check_entries(attribute.data_type_names, checking) unless loose
      elsif !auto
        types = attribute.data_type_names
        check_literals(types) unless types.empty?
      end

      attribute.empty_value(syntax) if value.kind.empty?
    end

    private def check_literals(types : Array(String)) : Nil
      values.each(&.check_literal(syntax, types))
    end

    private def check_entries(
      types : Array(String),
      checking : Functions::Checking,
    ) : Nil
      values.each do |value|
        if value.kind.entry?
          value.args.each { |part| Functions.check(part, checking) if part.kind.call? }
          check_part(value.args.first, [Schemas::Schema::TYPE_STRING], checking, key: true)
          check_part(value.args.last, types, checking)

          next value.args.last.check_literal(syntax, types)
        end
        next if value.kind.null? || value.kind.empty? || value.reading

        given = value.literal_type.try { |type| type.name.naming.article } || value.to_s

        raise Collections::EntriesExpectedError.new(value.position, syntax.property, given)
      end
    end

    private def check_part(
      part : Declarations::Value,
      types : Array(String),
      checking : Functions::Checking,
      key : Bool = false,
    ) : Nil
      return unless part.reading

      ([part] + part.fallbacks).each do |read|
        given = read.given(checking) || next
        shown = given.node.try(&.naming.article) || (key ? key_misfit(given) : listed(given)) || next
        raise KeyMismatchError.new(part.position, syntax.property, shown) if key

        raise TypeMismatchError.new(part.position, syntax.property, types, shown)
      end
    end

    private def listed(given : Functions::Given) : String?
      "a list" if given.shape.list? || given.shape.hash?
    end

    private def key_misfit(given : Functions::Given) : String?
      return "a list" if given.shape.list? || given.shape.hash?

      given.values.try(&.find { |type| type.name != Schemas::Schema::TYPE_STRING }).try(&.name.naming.article)
    end

    private def check_call(
      call : Declarations::Value,
      node_type : Schemas::NodeType,
      attribute : Attribute,
    ) : Nil
      checking = calls(node_type, syntax.place)
      call.given(checking).try { |given| check_data(call, given, attribute) }
      call.fallbacks.each do |fallback|
        next check_call(fallback, node_type, attribute) if fallback.reading

        named = fallback.given(checking).try { |given| given if given.reaches_nodes? }
        next check_data(call, named, attribute) if named

        fallback.check_literal(syntax, attribute.data_type_names)
      end
    end

    private def check_data(
      call : Declarations::Value,
      given : Functions::Given,
      attribute : Attribute,
    ) : Nil
      types = attribute.data_types
      collection = attribute.collection
      shown = given.node.try { |keyword| keyword.naming.article }
      shown ||= given.shown_misfit(collection, types)
      return unless shown

      entries = given.shape.hash? || given.shape.entry?
      raise Collections::EntriesExpectedError.new(call.position, syntax.property, shown) if collection.hash? && !entries

      raise TypeMismatchError.new(call.position, syntax.property, attribute.data_type_names, shown)
    end

    def computed? : Bool
      values.any?(&.computed?)
    end

    private def check_names : Nil
      values.skip(1).each(&.check_quoted)
    end
  end
end
