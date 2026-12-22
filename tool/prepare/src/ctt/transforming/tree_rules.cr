module Ctt::Transforming
  class TreeRules
    @sources : Schemas::InlineTypes?

    getter blocks : Array(Syntax::Rules)
    getter selectors : Selectors::SelectorChecker
    getter reads : Selectors::SelectorChecker
    getter error_rules = [] of Syntax::Rule

    def initialize(
      blocks : Array(Syntax::Rules), @schema : Schemas::Schema, custom_attributes : Attributes::CustomAttributes,
      reads : Selectors::SelectorChecker? = nil,
    )
      @sources = reads.try { |source| Schemas::InlineTypes.new(source.schema.keywords.to_set) }
      @selectors = Selectors::SelectorChecker.new(schema)
      @selectors.custom_attributes = custom_attributes
      @reads = reads || @selectors
      @selectors.read_source = reads.try(&.schema)
      @blocks = resolved(blocks)
    end

    def resolved(blocks : Array(Syntax::Rules)) : Array(Syntax::Rules)
      blocks = Selectors::TargetReads.new.resolve(blocks) if @sources
      inline = Schemas::InlineTypes.new(@schema.keywords.to_set)

      Selectors::ShortNames.new(inline, @sources, @schema).resolve(blocks)
    end
  end
end
