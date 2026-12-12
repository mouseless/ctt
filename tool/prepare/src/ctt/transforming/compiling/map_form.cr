require "./form"

module Ctt::Transforming::Compiling
  struct MapForm < Form
    def phase(types : Set(Attributes::AttributeType)) : Layers::Phase?
      Layers::Phase::Build
    end

    private def emit(declared : Declared, emitter : Emitter) : Nil
      Rules::MapChecker.new(declared.rule, declared.syntax, declared.selectors, declared.reads).check
      node_type = Attributes::AttributeType::NodeType
      emitter << Rules::MapDeclaration.new(**emitter.fields(declared, node_type, nil, false))
      return unless declared.held.try(&.[1])

      implied(declared, emitter)
    end

    private def implied(declared : Declared, emitter : Emitter) : Nil
      fields = emitter.fields(declared, Attributes::AttributeType::NodeType, nil, true)
      emitter << Extensions::ChildNodeDeclaration.new(**fields)
    end
  end
end
