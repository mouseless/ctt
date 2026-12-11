require "./form"

module Ctt::Transforming::Compiling
  abstract struct ValuedForm < Form
    def phase(types : Set(Attributes::AttributeType)) : Layers::Phase?
      types.any? { |type| type.mark? || type.ref? } ? Layers::Phase::Build : Layers::Phase::Configure
    end

    private def emit(declared : Declared, emitter : Emitter) : Nil
      checker = declared.value_checker
      auto = checker.value.auto?
      checker.check
      given = written_value(declared.syntax) unless auto || checker.computed?

      emit_value(declared, emitter, attribute_type(declared.types), given, auto)
    end

    private def emit_value(
      declared : Declared,
      emitter : Emitter,
      attribute_type : Attributes::AttributeType,
      given : Trees::Value?,
      auto : Bool,
    ) : Nil
      emitter << declaration(emitter.fields(declared, attribute_type, given, auto))
    end

    private abstract def declaration(fields) : Declarations::Declaration

    private def attribute_type(types : Set(Attributes::AttributeType)) : Attributes::AttributeType
      return Attributes::AttributeType::Ref if types.includes?(Attributes::AttributeType::Ref)
      return Attributes::AttributeType::Mark if types.includes?(Attributes::AttributeType::Mark)

      Attributes::AttributeType::DataType
    end

    private def written_value(syntax : Syntax::Declaration) : Trees::Value
      value = syntax.value

      Syntax::Value.combined(value.kind.call? ? Functions.added(value) : syntax.values)
    end
  end

  struct ValueForm < ValuedForm
    private def declaration(fields) : Declarations::Declaration
      Attributes::ValueDeclaration.new(**fields)
    end
  end

  struct RefForm < ValuedForm
    private def declaration(fields) : Declarations::Declaration
      CrossLinks::RefDeclaration.new(**fields)
    end
  end

  struct EntryForm < ValuedForm
    private def declaration(fields) : Declarations::Declaration
      Collections::EntryDeclaration.new(**fields)
    end
  end

  struct SplitForm < ValuedForm
    def phase(types : Set(Attributes::AttributeType)) : Layers::Phase?
      Layers::Phase::Build
    end

    private def emit_value(
      declared : Declared,
      emitter : Emitter,
      attribute_type : Attributes::AttributeType,
      given : Trees::Value?,
      auto : Bool,
    ) : Nil
      slot = emitter.slot
      built = emitter.fields(declared, Attributes::AttributeType::DataType, nil, auto, declared.phase, slot)
      emitter << Extensions::ValueSlotDeclaration.new(**built)
      emitter << declaration(emitter.fields(declared, attribute_type, given, auto, declared.union.value_phase, slot))
    end

    private def declaration(fields) : Declarations::Declaration
      Attributes::ValueDeclaration.new(**fields)
    end
  end
end
