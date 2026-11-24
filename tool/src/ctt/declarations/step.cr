module Ctt::Declarations
  abstract struct Step
    getter rule : Syntax::Rule
    getter declaration : Syntax::Declaration
    getter attribute_type : Attributes::AttributeType?
    getter phase : Layers::Phase
    getter name : String
    getter name_id : Int32
    getter value : JSON::Any?
    getter key : Int64
    getter order : String
    getter tier : String?
    getter sequence : Int32
    getter auto : Bool

    def initialize(
      @rule : Syntax::Rule,
      @declaration : Syntax::Declaration,
      @attribute_type : Attributes::AttributeType?,
      @phase : Layers::Phase,
      @name : String,
      @name_id : Int32,
      @value : JSON::Any?,
      @key : Int64,
      @order : String,
      @tier : String?,
      @sequence : Int32,
      @auto : Bool = false,
    )
    end

    abstract def run(node : Trees::Node, state : Transforming::RunState) : Nil

    def with_sequence(sequence : Int32) : self
      copy = dup
      copy.sequence = sequence

      copy
    end

    protected def sequence=(@sequence : Int32) : Int32
    end

    def paths(node : Trees::Node) : Array(Int32)
      rule.selectors.each_index.select { |at| rule.selectors[at].matches?(node) }.to_a
    end

    def custom_attribute? : Bool
      false
    end

    def function : Functions::ListFunction?
      Functions.list(declaration.value) if attribute_type.try { |type| type.data_type? || type.mark? }
    end
  end
end
