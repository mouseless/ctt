require "../declarations/checker"

module Ctt::Attributes
  struct ValueChecker < Declarations::Checker
    def check : Nil
      block_on_data if declaration.value.kind.block?
      check_names
      edited = selectors.schema.try(&.id?(declaration.property)) || false
      rule.selectors.each do |selector|
        node_type = selectors.named_type_of(selector)
        raise Trees::IdEditedError.new(declaration.position, declaration.property) if edited && node_type.nil?

        node_types_given(node_type).each do |given, attribute|
          check_attribute(given, attribute, node_type && given)
        end
      end
    end

    private def block_on_data : NoReturn
      value = declaration.value
      types = selectors.given_on(rule) { |given| data_types(given, declaration.property) }
      raise Diagnostics::NotSupportedError.new(value.position, value.text) unless types

      raise TypeMismatchError.new(value.position, declaration.property, types, "a node")
    end

    private def data_types(node_type : Schemas::NodeType, name : String) : Array(String)?
      attribute = node_type.attribute_named(name) || return nil

      names = attribute.type_names
      names unless attribute.attribute_type.ref? || names.empty?
    end

    private def node_types_given(node_type : Schemas::NodeType?) : Array({Schemas::NodeType, Attribute})
      unless node_type
        node_types = selectors.schema.try(&.node_types.values) || [] of Schemas::NodeType

        return node_types.compact_map do |any|
          any.attribute_named(declaration.property).try { |attribute| {any, attribute} }
        end
      end

      attribute = node_type.attribute_named(declaration.property) || raise UnknownAttributeError.new(
        declaration.position,
        node_type.keyword,
        declaration.property,
        node_type.attribute_names,
      )

      [{node_type, attribute}]
    end

    private def check_attribute(
      node_type : Schemas::NodeType,
      attribute : Attribute,
      named : Schemas::NodeType?,
    ) : Nil
      edited = selectors.schema.try(&.id?(declaration.property))
      raise Trees::IdEditedError.new(declaration.position, declaration.property) if edited

      auto = value.checked_auto?
      if null = (value.null? ? value.syntax : Functions.null_argument(value.syntax))
        raise TypeMismatchError.new(null.position, attribute.key, attribute.type_names, Syntax::Value::WORD_NULL)
      end

      if attribute.attribute_type.ref?
        return CrossLinks::RefChecker.new(declaration, value, selectors).check(node_type, attribute, auto)
      end

      checking = Functions::Checking.new(named, selectors, declaration.place)
      if Functions.reading?(value.syntax)
        Functions.check(value, checking)
        check_call(value, node_type, attribute)
      elsif value.kind.call?
        function = Functions.checked_list(value.syntax) || Functions.unbuilt(value.syntax)
        function.check(declaration, value, attribute.collection.single? ? nil : attribute.data_type_names, checking)
      end

      if attribute.collection.hash?
        loose = auto || declaration.place.try(&.loose)
        check_entries(attribute.data_type_names, checking) unless loose
      elsif !auto
        types = attribute.data_type_names
        check_literals(types) unless types.empty?
      end

      attribute.empty_value(declaration) if value.kind.empty?
    end

    private def check_literals(types : Array(String)) : Nil
      values.each(&.check_literal(declaration, types))
    end

    private def check_entries(
      types : Array(String),
      checking : Functions::Checking,
    ) : Nil
      values.each do |value|
        if value.kind.entry?
          value.args.each { |part| Functions.check(part, checking) if part.kind.call? }
          check_part(value.args.first, [Schemas::Schema::TYPE_STRING], checking)
          check_part(value.args.last, types, checking)

          next value.args.last.check_literal(declaration, types)
        end
        next if value.kind.null? || value.kind.empty? || Functions.reading?(value.syntax)

        given = value.literal_type.try { |type| type.name.naming.article } || value.syntax.to_s

        raise Collections::EntriesExpectedError.new(value.position, declaration.property, given)
      end
    end

    private def check_part(
      part : Declarations::Value,
      types : Array(String),
      checking : Functions::Checking,
    ) : Nil
      return unless Functions.reading?(part.syntax)

      ([part] + part.fallbacks).each do |read|
        keyword = Functions.given(read.syntax, checking).try(&.node) || next

        raise TypeMismatchError.new(part.position, declaration.property, types, keyword.naming.article)
      end
    end

    private def check_call(
      call : Declarations::Value,
      node_type : Schemas::NodeType,
      attribute : Attribute,
    ) : Nil
      checking = Functions::Checking.new(node_type, selectors, declaration.place)
      Functions.given(call.syntax, checking).try { |given| check_data(call, given, attribute) }
      call.fallbacks.each do |fallback|
        next check_call(fallback, node_type, attribute) if Functions.reading?(fallback.syntax)

        named = Functions.given(fallback.syntax, checking).try { |given| given if given.reaches_nodes? }
        next check_data(call, named, attribute) if named

        fallback.check_literal(declaration, attribute.data_type_names)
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

      raise Collections::EntriesExpectedError.new(call.position, declaration.property, shown) if collection.hash?

      raise TypeMismatchError.new(call.position, declaration.property, attribute.data_type_names, shown)
    end

    def computed? : Bool
      values.any?(&.computed?)
    end

    private def check_names : Nil
      values.skip(1).each(&.check_quoted)
    end
  end
end
