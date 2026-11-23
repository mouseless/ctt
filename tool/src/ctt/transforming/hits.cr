module Ctt::Transforming
  # Whether each rule hit a node as it ran, by where it's written: a rule's
  # steps share its place, a nested rule has its own. An `!optional` rule
  # may miss, and a node's block hits wherever its declaration builds, so
  # neither counts.
  class Hits
    def initialize
      @rules = {} of Position => {Syntax::Rule, Bool}
    end

    def record(rule : Syntax::Rule, hit : Bool) : Nil
      return if rule.optional || rule.block

      @rules[rule.position] = {rule, hit || @rules[rule.position]?.try(&.[1]) || false}
    end

    def misses : Array(Error)
      @rules.values.reject(&.[1]).map { |(rule, _)| NoHitError.new(rule.position, rule.text).as(Error) }
    end
  end
end
