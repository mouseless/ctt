module Ctt::Transforming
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
