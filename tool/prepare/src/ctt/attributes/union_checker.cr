require "../declarations/checker"

module Ctt::Attributes
  struct UnionChecker < Declarations::Checker
    def split? : Bool
      attribute = union_attribute || return false
      union = attribute.union.not_nil!

      union.kind.splits?(union, attribute.collection, self)
    end

    def written? : Bool
      !(value.list || value.auto? || value.kind.none? || value.kind.empty?)
    end

    def marks_take? : Bool
      union = union_attribute.try(&.union) || return false
      syntax.values.all? do |each|
        given = Declarations::Value.of(each).given(checking).try(&.values) || next false

        union.marks_take?(DataType.flat(given))
      end
    end

    def value_phase : Layers::Phase
      marks_take? ? Layers::Phase::Build : Layers::Phase::Configure
    end

    def list_phase(phase : Layers::Phase?) : Layers::Phase?
      configures? ? Layers::Phase::Configure : phase
    end

    private def configures? : Bool
      union_attribute.try(&.union).try(&.kind.configures?(value)) || false
    end

    def given_items : Set(Int32)
      given = Set(Int32).new
      attribute = union_attribute || return given
      return given if attribute.collection.single?

      kind = attribute.union.not_nil!.kind
      syntax.values.each_with_index do |each, at|
        value = Declarations::Value.of(each)
        given << at if kind.item_given?(value, selectors.schema) && !gives_nodes?(value)
      end

      given
    end

    def value_item?(value : Declarations::Value) : Bool
      union_attribute.not_nil!.union.not_nil!.kind.value_given?(value, selectors.schema) && !gives_nodes?(value)
    end

    private def gives_nodes?(value : Declarations::Value) : Bool
      return false unless value.reading

      value.given(checking).try { |given| !given.node.nil? } || false
    end

    private def checking : Functions::Checking
      calls(rule.selectors.first?.try { |selector| selectors.named_type_of(selector) })
    end

    private def union_attribute : Attribute?
      selectors.given_on(rule) do |node_type|
        attribute = node_type.attribute_named(syntax.property) || next

        attribute if attribute.union
      end
    end
  end
end
