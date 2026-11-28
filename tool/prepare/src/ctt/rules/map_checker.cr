require "../declarations/checker"

module Ctt::Rules
  struct MapChecker < Declarations::Checker
    def initialize(
      rule : Syntax::Rule,
      declaration : Syntax::Declaration,
      selectors : Selectors::SelectorChecker,
      @reads : Selectors::SelectorChecker,
    )
      super(rule, declaration, selectors)
    end

    def check : Nil
      attributes = rule.selectors.compact_map { |selector| attribute_on(selectors.named_type_of(selector)) }
      return if keyword?
      raise ValueInMapError.new(value.position, value.to_s) unless value.kind.call?

      checking = Functions::Checking.new(nil, @reads)
      return value.args.each { |argument| Functions.check(argument, checking) } if removal?

      Functions.check(value, checking)
      attributes.each { |attribute| check_given(attribute) }
    end

    def removal? : Bool
      value.list.is_a?(Functions::Remove)
    end

    def keyword? : Bool
      value.kind.empty? || value.kind.null? || value.checked_auto?
    end

    private def attribute_on(node_type : Schemas::NodeType?) : Attributes::Attribute?
      node_type = node_type || return nil

      node_type.attribute_named(declaration.property) || raise Attributes::UnknownAttributeError.new(
        declaration.position,
        node_type.keyword,
        declaration.property,
        node_type.attribute_names,
      )
    end

    private def check_given(attribute : Attributes::Attribute) : Nil
      return unless attribute.attribute_type.data_type? && attribute.collection.single?

      node = value.given(Functions::Checking.new(nil, @reads)).try(&.node) || return

      raise Attributes::TypeMismatchError.new(
        value.position,
        declaration.property,
        attribute.data_type_names,
        node.naming.article,
      )
    end
  end
end
