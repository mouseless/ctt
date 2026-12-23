module Ctt::Transforming::Compiling
  class Emitter
    @compiled = [] of Declarations::Declaration
    @slots = 0

    def initialize(@layers : Layers::Matrix)
    end

    def size : Int32
      @compiled.size
    end

    def take : Array(Declarations::Declaration)
      taken = @compiled
      @compiled = [] of Declarations::Declaration

      taken
    end

    def slot : Int32
      @slots += 1
    end

    def <<(declaration : Declarations::Declaration) : Nil
      @compiled << declaration
    end

    def order(declared : Declared) : String
      @layers.name(resolved(declared), declared.phase)
    end

    def fields(
      declared : Declared,
      attribute_type : Attributes::AttributeType?,
      value : Trees::Value?,
      auto : Bool,
      phase : Layers::Phase? = declared.phase,
      slot : Int32? = nil,
    )
      syntax = declared.syntax
      order = resolved(declared)
      name = syntax.property

      {
        rule:           declared.rule,
        syntax:         syntax,
        attribute_type: attribute_type,
        phase:          phase,
        name:           name,
        name_id:        name.naming.id,
        value:          value,
        key:            @layers.value(order, phase),
        order:          @layers.name(order, phase),
        tier:           order.global ? nil : order.tier,
        sequence:       @compiled.size,
        auto:           auto,
        slot:           slot,
      }
    end

    private def resolved(declared : Declared) : Layers::ResolvedOrder
      @layers.resolve(declared.outer, declared.syntax.order)
    end
  end
end
