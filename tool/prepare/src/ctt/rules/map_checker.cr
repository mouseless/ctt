require "../declarations/checker"

module Ctt::Rules
  struct MapChecker < Declarations::Checker
    def check : Nil
      attributes = rule.selectors.compact_map { |selector| attribute_on(selectors.named_type_of(selector)) }
      attributes.each do |attribute|
        next unless attribute.collection.single? && attribute.attribute_type.data_type?

        type = Attributes::DataType.shown(attribute.data_type_names.first)
        raise ValueInMapError.primitive(syntax.position, syntax.property, type)
      end
      return if keyword?

      check_found(value)
      check_converted(value)
      checking = calls(nil)
      if reordering = value.list.as?(Functions::ReorderingFunction)
        return attributes.each { |attribute| reordering.check(syntax, value, attribute, checking) }
      end

      if removal?
        return value.args.each do |argument|
          check_found(argument)
          Functions.check(argument, checking)
        end
      end

      Functions.check(value, checking)
      attributes.each { |attribute| check_given(attribute) }
    end

    def removal? : Bool
      value.list.is_a?(Functions::Remove)
    end

    def keyword? : Bool
      value.kind.empty? || value.kind.none? || value.auto?
    end

    private def check_found(given : Declarations::Value) : Nil
      raise ValueInMapError.literal(given.position, given.to_s) unless found?(given)
    end

    private def check_converted(given : Declarations::Value) : Nil
      raise ConversionInMapError.new(given.position, given.text) if given.reading.is_a?(Functions::ConvertingFunction)

      return if given.list.is_a?(Functions::Sort)

      arguments = given.reading.is_a?(Functions::ToSorted) ? given.args.first(1) : given.args
      (arguments + given.from).each { |argument| check_converted(argument) }
    end

    private def found?(given : Declarations::Value) : Bool
      return true if removal? && Functions::Move.id_name(given.syntax)

      given.kind.call? && given.text != Functions::Var::NAME
    end

    private def attribute_on(node_type : Schemas::NodeType?) : Attributes::Attribute?
      node_type = node_type || return nil
      node_type.check_name(syntax.property, syntax.position)

      node_type.attribute_named(syntax.property, syntax.exact) || raise Attributes::UnknownAttributeError.new(
        syntax.position,
        node_type.keyword,
        syntax.property,
        node_type.attribute_names,
      )
    end

    private def check_given(attribute : Attributes::Attribute) : Nil
      return unless attribute.attribute_type.data_type? && attribute.collection.single?

      node = value.given(calls(nil)).try(&.node) || return

      raise Attributes::TypeMismatchError.new(
        value.position,
        syntax.property,
        attribute.data_type_names,
        node.naming.article,
      )
    end
  end
end
