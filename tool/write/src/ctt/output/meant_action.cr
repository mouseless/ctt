module Ctt::Output
  struct MeantAction
    def initialize(@schema : Schemas::Schema, @attribute : Attributes::Attribute, @value : Syntax::Value, @maps : Bool)
    end

    def action : Transforming::Action
      return Transforming::Action::Remove if @value.kind.none?
      Functions.list(@value).try { |function| return function.action }

      mark = !@maps && @attribute.attribute_type.mark?
      return mark ? Transforming::Action::Remove : Transforming::Action::Edit if @value.kind.empty?
      return Transforming::Action::Add if @maps || builds?

      @attribute.marks? ? marking : Transforming::Action::Edit
    end

    private def builds? : Bool
      return false unless @attribute.holds_nodes?

      union = @attribute.union || return true
      !union.kind.value_given?(Declarations::Value.of(@value), @schema)
    end

    private def marking : Transforming::Action
      return Transforming::Action::Add if @value.auto? || @value.text == true.to_s && @value.kind.boolean?

      @value.kind.boolean? ? Transforming::Action::Remove : Transforming::Action::Edit
    end
  end
end
