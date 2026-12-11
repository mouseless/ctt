require "./form"

module Ctt::Transforming::Compiling
  struct ChildForm < Form
    def initialize(@children : Array(Schemas::NodeType))
    end

    def phase(types : Set(Attributes::AttributeType)) : Layers::Phase?
      Layers::Phase::Build
    end

    private def emit(declared : Declared, emitter : Emitter) : Nil
      syntax, union = declared.syntax, declared.union
      given, built = union.items
      return entry(declared, emitter) if built.empty? && syntax.place.try(&.entries)
      declared.with_values(built).child_checker.check(@children) unless built.empty?

      value = syntax.value
      cleared = Trees::NONE if value.kind.none?
      slot = emitter.slot unless given.empty?
      phase = union.node_phase(declared.phase)
      fields = emitter.fields(declared, Attributes::AttributeType::NodeType, cleared, value.auto?, phase, slot)
      emitter << Extensions::ChildNodeDeclaration.new(**fields)
      slot.try { |held| placed_values(declared.with_values(given), emitter, held) }
    end

    private def entry(declared : Declared, emitter : Emitter) : Nil
      checker = declared.value_checker
      checker.check

      fields = emitter.fields(declared, Attributes::AttributeType::DataType, nil, checker.value.auto?)
      emitter << Collections::EntryDeclaration.new(**fields)
    end

    private def placed_values(declared : Declared, emitter : Emitter, slot : Int32) : Nil
      declared.value_checker.check
      phase = declared.union.value_phase
      fields = emitter.fields(declared, Attributes::AttributeType::DataType, nil, false, phase, slot)
      emitter << Extensions::PlacedValuesDeclaration.new(**fields)
    end
  end
end
