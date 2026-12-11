require "./form"

module Ctt::Transforming::Compiling
  struct CustomForm < Form
    def initialize(@map : Bool)
    end

    def phase(types : Set(Attributes::AttributeType)) : Layers::Phase?
      nil
    end

    def compile(declared : Declared, emitter : Emitter) : Nil
      emit(declared, emitter)
    end

    private def emit(declared : Declared, emitter : Emitter) : Nil
      value = declared.syntax.value
      raise Rules::ValueInMapError.literal(value.position, value.to_s) if @map

      syntax, selectors, reads = declared.syntax, declared.selectors, declared.reads
      Attributes::CustomAttributeChecker.new(declared.rule, syntax, selectors, reads).check
      emitter << Attributes::CustomAttributeDeclaration.new(**emitter.fields(declared, nil, nil, false))
    end
  end
end
