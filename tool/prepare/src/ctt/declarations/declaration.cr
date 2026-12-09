module Ctt::Declarations
  abstract struct Declaration
    getter rule : Syntax::Rule
    getter syntax : Syntax::Declaration
    getter attribute_type : Attributes::AttributeType?
    getter phase : Layers::Phase?
    getter name : String
    getter name_id : Int32
    getter value : Trees::Value?
    getter key : Int64
    getter order : String
    getter tier : String?
    getter sequence : Int32
    getter auto : Bool
    getter slot : Int32?
    getter values : Array(Value)

    def initialize(
      @rule : Syntax::Rule,
      @syntax : Syntax::Declaration,
      @attribute_type : Attributes::AttributeType?,
      @phase : Layers::Phase?,
      @name : String,
      @name_id : Int32,
      @value : Trees::Value?,
      @key : Int64,
      @order : String,
      @tier : String?,
      @sequence : Int32,
      @auto : Bool = false,
      @slot : Int32? = nil,
    )
      @values = @syntax.values.map { |value| Value.of(value) }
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

    def read_values : Array(Syntax::Value)
      syntax.values
    end

    def edited_names : Array(Int32)
      [name_id]
    end

    def custom_attribute? : Bool
      false
    end

    def function : Functions::ListFunction?
      compiled.list if attribute_type.try { |type| type.data_type? || type.mark? }
    end
  end
end
