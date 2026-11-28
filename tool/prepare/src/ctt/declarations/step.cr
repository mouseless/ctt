module Ctt::Declarations
  abstract struct Step
    getter rule : Syntax::Rule
    getter declaration : Syntax::Declaration
    getter attribute_type : Attributes::AttributeType?
    getter phase : Layers::Phase?
    getter name : String
    getter name_id : Int32
    getter value : JSON::Any?
    getter key : Int64
    getter order : String
    getter tier : String?
    getter sequence : Int32
    getter auto : Bool
    getter values : Array(Value)

    def initialize(
      @rule : Syntax::Rule,
      @declaration : Syntax::Declaration,
      @attribute_type : Attributes::AttributeType?,
      @phase : Layers::Phase?,
      @name : String,
      @name_id : Int32,
      @value : JSON::Any?,
      @key : Int64,
      @order : String,
      @tier : String?,
      @sequence : Int32,
      @auto : Bool = false,
    )
      @values = @declaration.values.map { |value| Value.of(value) }
    end

    def compiled : Value
      values.first
    end

    def with_sequence(sequence : Int32) : self
      copy = dup
      copy.sequence = sequence

      copy
    end

    protected def sequence=(@sequence : Int32) : Int32
    end

    def custom_attribute? : Bool
      false
    end

    def function : Functions::ListFunction?
      compiled.list if attribute_type.try { |type| type.data_type? || type.mark? }
    end
  end
end
