module Ctt::Transforming::Compiling
  abstract struct Form
    abstract def phase(types : Set(Attributes::AttributeType)) : Layers::Phase?

    def compile(declared : Declared, emitter : Emitter) : Nil
      declared.refuse_unknown_name
      emit(declared, emitter)
    end

    private abstract def emit(declared : Declared, emitter : Emitter) : Nil
  end
end
