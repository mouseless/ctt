module Ctt::Transforming::Compiling
  record Declared,
    rule : Syntax::Rule,
    syntax : Syntax::Declaration,
    outer : Layers::ResolvedOrder,
    types : Set(Attributes::AttributeType),
    held : {Array(Schemas::NodeType), Attributes::CollectionShape?}?,
    tree_rules : TreeRules,
    union : Attributes::UnionChecker,
    form : Form do
    def phase : Layers::Phase?
      union.list_phase(form.phase(types))
    end

    def selectors : Selectors::SelectorChecker
      tree_rules.selectors
    end

    def reads : Selectors::SelectorChecker
      tree_rules.reads
    end

    def child_checker : Extensions::ChildNodeChecker
      Extensions::ChildNodeChecker.new(rule, syntax, selectors, reads)
    end

    def value_checker : Attributes::ValueChecker
      Attributes::ValueChecker.new(rule, syntax, selectors, reads)
    end

    def with_values(values : Array(Syntax::Value)) : Declared
      given = syntax.copy_with(values: values)

      copy_with(syntax: given, union: Attributes::UnionChecker.new(rule, given, selectors, reads))
    end

    def refuse_unknown_name : Nil
      return unless types.empty? && syntax.place.nil? && rule.allows?(Attributes::UnknownAttributeError::CODE)
      return unless rule.selectors.all? { |selector| selectors.named_type_of(selector).nil? }

      names = selectors.schema.attribute_names
      return if names.any?(&.naming.same?(syntax.property))

      raise Selectors::AnyNodeTypeAttributeError.new(syntax.position, syntax.property, names)
    end
  end
end
