module Ctt::Rules
  class Hits
    private record RuleHits,
      rule : Syntax::Rule,
      rule_kind : String?,
      written : Hash(String, Syntax::Selector) = {} of String => Syntax::Selector,
      hit : Set(String) = Set(String).new
    private record Fit, rule : Syntax::Rule, syntax : Syntax::Declaration, fits : Bool

    def initialize
      @rules = {} of Position => RuleHits
      @fits = {} of Position => Fit
    end

    def fit(declaration : Declarations::Declaration, hits : Array(Trees::Node)) : Nil
      return if declaration.rule.allows?(Attributes::UnknownAttributeError::CODE) || declaration.rule.block
      return if hits.empty? || declaration.custom_attribute?

      syntax = declaration.syntax
      fits = hits.any?(&.node_type.attribute_key(syntax.property))
      before = @fits[syntax.position]?.try(&.fits) || false
      @fits[syntax.position] = Fit.new(declaration.rule, syntax, before || fits)
    end

    def record(declaration : Declarations::Declaration, hits : Array(Trees::Node), tree_name : Trees::TreeName) : Nil
      rule = declaration.rule
      return if rule.allows?(NoHitError::CODE) || rule.block

      rule_hits = @rules[rule.position] ||= RuleHits.new(rule, declaration.rule_kind(tree_name))
      rule.selectors.each { |selector| rule_hits.written[selector.text] ||= selector }
      return if hits.empty?

      if rule.selectors.size == 1
        rule_hits.hit << rule.selectors.first.text
      else
        missed = rule.selectors.reject { |selector| rule_hits.hit.includes?(selector.text) }
        hits.each do |node|
          break if missed.empty?

          missed.reject! do |selector|
            selector.structural.matches?(node).tap { |hit| rule_hits.hit << selector.text if hit }
          end
        end
      end
    end

    def misses : Array(Error)
      missed = @rules.values.select(&.hit.empty?).map do |rule_hits|
        NoHitError.new(rule_hits.rule.position, rule_hits.rule.text, rule_kind: rule_hits.rule_kind).as(Error)
      end
      unfit = @fits.values.reject(&.fits).map do |fit|
        FitsNoNodeError.new(fit.syntax.position, fit.rule.text, fit.syntax.property).as(Error)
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
