require "../declarations/checker"

module Ctt::Rules
  struct MapChecker < Declarations::Checker
    def check : Nil
      attributes = rule.selectors.compact_map { |selector| attribute_on(selectors.named_type_of(selector)) }
      attributes.each do |attribute|
        next unless attribute.collection.single? && attribute.attribute_type.data_type?

        type = attribute.data_type_names.first.naming.article
        raise ValueInMapError.primitive(declaration.position, declaration.property, type)
      end
      return if keyword?

      check_found(value)
      checking = calls(nil)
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
      value.kind.empty? || value.kind.null? || value.auto?
    end

    private def check_found(given : Declarations::Value) : Nil
      raise ValueInMapError.literal(given.position, given.to_s) unless found?(given)
    end

    private def found?(given : Declarations::Value) : Bool
      given.kind.call? && given.text != Functions::Var::NAME
    end

    private def attribute_on(node_type : Schemas::NodeType?) : Attributes::Attribute?
      node_type = node_type || return nil
      node_type.check_name(declaration.property, declaration.position)

      node_type.attribute_named(declaration.property) || raise Attributes::UnknownAttributeError.new(
        declaration.position,
        node_type.keyword,
        declaration.property,
        node_type.attribute_names,
      )
    end

    private def check_given(attribute : Attributes::Attribute) : Nil
      return unless attribute.attribute_type.data_type? && attribute.collection.single?

      node = value.given(calls(nil)).try(&.node) || return

      raise Attributes::TypeMismatchError.new(
        value.position,
        declaration.property,
        attribute.data_type_names,
        node.naming.article,
      )
    end
  end
end
