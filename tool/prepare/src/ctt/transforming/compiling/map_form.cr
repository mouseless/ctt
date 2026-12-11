require "./form"

module Ctt::Transforming::Compiling
  struct MapForm < Form
    def phase(types : Set(Attributes::AttributeType)) : Layers::Phase?
      Layers::Phase::Build
    end

    private def emit(declared : Declared, emitter : Emitter) : Nil
      syntax = declared.syntax
      checker = Rules::MapChecker.new(declared.rule, syntax, declared.selectors, declared.reads)
      checker.check
      node_type = Attributes::AttributeType::NodeType
      emitter << Rules::MapDeclaration.new(**emitter.fields(declared, node_type, nil, false))
      return unless declared.held.try(&.[1])
      return implied(declared, emitter, nil, true) unless checker.keyword?
      return if syntax.drops_picked?

      value = syntax.value
      implied(declared, emitter, value.kind.none? ? Trees::NONE : nil, value.auto?)
    end

    private def implied(declared : Declared, emitter : Emitter, value : Trees::Value?, auto : Bool) : Nil
      fields = emitter.fields(declared, Attributes::AttributeType::NodeType, value, auto)
      emitter << Extensions::ChildNodeDeclaration.new(**fields)
    end
  end
end
