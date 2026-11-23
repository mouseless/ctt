module Ctt::Transforming
  class Hits
    def initialize
      @rules = {} of Position => {Syntax::Rule, Set(Int32)}
    end

    def record(rule : Syntax::Rule, paths : Array(Int32)) : Nil
      return if rule.optional || rule.block

      _, hit = @rules[rule.position] ||= {rule, Set(Int32).new}
      hit.concat(paths)
    end

    def misses : Array(Error)
      @rules.values.select { |(_, hit)| hit.empty? }.map { |(rule, _)| NoHitError.new(rule.position, rule.text).as(Error) }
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
