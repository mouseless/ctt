module Ctt::Transforming
  class TreeRules
    getter blocks : Array(Syntax::Rules)
    getter selectors : Selectors::SelectorChecker
    getter reads : Selectors::SelectorChecker

    def initialize(
      @blocks : Array(Syntax::Rules), schema : Schemas::Schema, custom_attributes : Attributes::CustomAttributes,
      reads : Selectors::SelectorChecker? = nil,
    )
      @selectors = Selectors::SelectorChecker.new(schema)
      @selectors.custom_attributes = custom_attributes
      @reads = reads || @selectors
      @selectors.read_source = reads.try(&.schema)
    end
  end
end
