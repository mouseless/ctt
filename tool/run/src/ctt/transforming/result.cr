module Ctt::Transforming
  record Replay, program : Program, tree : Trees::Tree

  class Result
    include Trees::TreePair

    RULE_KIND_SOURCE = Parsing::TokenNonterminals::TREE_SOURCE
    RULE_KIND_MAP    = "map"
    RULE_KINDS       = [RULE_KIND_SOURCE, RULE_KIND_MAP, Parsing::TokenNonterminals::TREE_TARGET]

    getter checks : RunChecks

    def initialize(
      trees : Trees::TreeContainer, @history : History, @checks : RunChecks,
      @replay : Replay? = nil,
      @custom_attributes = {} of String => Syntax::CustomAttribute,
    )
      @source = trees.source
      @target = trees.target
    end
  end
end
