module Ctt::Transforming
  class Hits
    def initialize
      @rules = {} of Position => {Syntax::Rule, Set(Int32)}
      @fits = {} of Position => {Syntax::Rule, Syntax::Declaration, Bool}
    end

    def fit(step : Step, hits : Array(Domain::Node)) : Nil
      return if step.rule.optional || step.rule.block || hits.empty? || step.action.custom?

      declaration = step.declaration
      fits = hits.any?(&.node_type.field(declaration.property))
      _, _, before = @fits[declaration.position]? || {step.rule, declaration, false}
      @fits[declaration.position] = {step.rule, declaration, before || fits}
    end

    def record(step : Step, hits : Array(Domain::Node)) : Nil
      rule = step.rule
      return if rule.optional || rule.block

      _, hit = @rules[rule.position] ||= {rule, Set(Int32).new}
      return if hits.empty? || hit.size == rule.selectors.size

      if rule.selectors.size == 1
        hit << 0
      else
        hits.each { |node| hit.concat(step.paths(node)) }
      end
    end

    def misses : Array(Error)
      missed = @rules.values.select { |(_, hit)| hit.empty? }.map do |(rule, _)|
        NoHitError.new(rule.position, rule.text).as(Error)
      end
      unfit = @fits.values.reject(&.[2]).map do |(rule, declaration, _)|
        FitsNoNodeError.new(declaration.position, rule.text, declaration.property).as(Error)
      end

      missed + unfit
    end

    def warnings : Array(Diagnostics::Diagnostic)
      @rules.values.reject { |(_, hit)| hit.empty? }.flat_map do |(rule, hit)|
        rule.selectors.each_with_index.reject { |_, index| hit.includes?(index) }.map do |selector, _|
          error = NoHitError.new(written(rule, selector), selector.text, rule.position)

          error.diagnostic.copy_with(severity: Diagnostics::Diagnostic::SEVERITY_WARNING)
        end
      end
    end

    private def written(rule : Syntax::Rule, selector : Syntax::Selector) : Position
      start = {rule.position.line, rule.position.column}
      selector.compounds.map(&.position).find { |at| {at.line, at.column} >= start } || rule.position
    end
  end
end
