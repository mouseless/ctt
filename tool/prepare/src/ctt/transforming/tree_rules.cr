module Ctt::Transforming
  class TreeRules
    getter blocks : Array(Syntax::Rules)
    getter selectors : Selectors::SelectorChecker
    getter reads : Selectors::SelectorChecker
    getter error_rules = [] of Syntax::Rule

    def initialize(
      @blocks : Array(Syntax::Rules), schema : Schemas::Schema, custom_attributes : Attributes::CustomAttributes,
      reads : Selectors::SelectorChecker? = nil,
    )
      sources = reads.try { |source| Schemas::InlineTypes.new(source.schema.keywords.to_set) }
      inline = Schemas::InlineTypes.new(schema.keywords.to_set)
      @blocks = Selectors::TargetReads.new.resolve(@blocks) if reads
      @blocks = Selectors::ShortNames.new(inline, sources, schema).resolve(@blocks)
      @selectors = Selectors::SelectorChecker.new(schema)
      @selectors.custom_attributes = custom_attributes
      @reads = reads || @selectors
      @selectors.read_source = reads.try(&.schema)
    end
  end
end
