module Ctt::Transforming
  record Replay, program : Program, tree : Trees::Tree

  class Result
    include Trees::TreePair

    RULE_KIND_SOURCE = Parsing::TokenNonterminals::TREE_SOURCE
    RULE_KIND_MAP    = "map"
    RULE_KIND_TARGET = Parsing::TokenNonterminals::TREE_TARGET
    RULE_KINDS       = [RULE_KIND_SOURCE, RULE_KIND_MAP, RULE_KIND_TARGET]

    getter history : History
    getter checks : RunChecks
    getter custom_attributes : Hash(String, Syntax::CustomAttribute)
    getter config : Hash(String, Trees::Value)
    getter exports : Array(Exports::Export)

    def initialize(
      trees : Trees::TreeContainer, @history : History, @checks : RunChecks,
      @replay : Replay? = nil,
      @custom_attributes = {} of String => Syntax::CustomAttribute,
      @config = {} of String => Trees::Value,
      @exports = [] of Exports::Export,
    )
      @source = trees.source
      @target = trees.target
    end
  end
end
