module Ctt::Rules
  class Hits
    private record RuleHits,
      rule : Syntax::Rule,
      rule_kind : String?,
      written : Hash(String, Syntax::Selector) = {} of String => Syntax::Selector,
      hit : Set(String) = Set(String).new
    private record Fit, rule : Syntax::Rule, declaration : Syntax::Declaration, fits : Bool

    def initialize
      @rules = {} of Position => RuleHits
      @fits = {} of Position => Fit
    end

    def fit(step : Declarations::Step, hits : Array(Trees::Node)) : Nil
      return if step.rule.optional || step.rule.block || hits.empty? || step.custom_attribute?

      declaration = step.declaration
      fits = hits.any?(&.node_type.attribute_key(declaration.property))
      before = @fits[declaration.position]?.try(&.fits) || false
      @fits[declaration.position] = Fit.new(step.rule, declaration, before || fits)
    end

    def record(step : Declarations::Step, hits : Array(Trees::Node), tree_name : Trees::TreeName) : Nil
      rule = step.rule
      return if rule.optional || rule.block

      rule_hits = @rules[rule.position] ||= RuleHits.new(rule, tree_name.inspected_as(step.is_a?(MapStep)))
      rule.selectors.each { |selector| rule_hits.written[selector.text] ||= selector }
      return if hits.empty?

      if rule.selectors.size == 1
        rule_hits.hit << rule.selectors.first.text
      else
        hits.each { |node| step.paths(node).each { |path| rule_hits.hit << rule.selectors[path].text } }
      end
    end

    def misses : Array(Error)
      missed = @rules.values.select(&.hit.empty?).map do |rule_hits|
        NoHitError.new(rule_hits.rule.position, rule_hits.rule.text, rule_kind: rule_hits.rule_kind).as(Error)
      end
      unfit = @fits.values.reject(&.fits).map do |fit|
        FitsNoNodeError.new(fit.declaration.position, fit.rule.text, fit.declaration.property).as(Error)
      end

      missed + unfit
    end

    def warnings : Array(Diagnostics::Diagnostic)
      @rules.values.reject(&.hit.empty?).flat_map do |rule_hits|
        rule = rule_hits.rule
        rule_hits.written.values.reject { |selector| rule_hits.hit.includes?(selector.text) }.map do |selector|
          error = NoHitError.new(written(rule, selector), selector.text, rule.position, rule_hits.rule_kind)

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
