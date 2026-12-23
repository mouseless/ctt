module Ctt::Selectors
  class TargetReads
    def resolve(blocks : Array(Syntax::Rules)) : Array(Syntax::Rules)
      blocks.map { |block| block.copy_with(rules: block.rules.map { |rule| resolve(rule) }) }
    end

    private def resolve(rule : Syntax::Rule) : Syntax::Rule
      rule.copy_with(selectors: rule.selectors.map { |selector| resolve(selector) })
    end

    def resolve(selector : Syntax::Selector) : Syntax::Selector
      selector.copy_with(compounds: selector.compounds.map { |compound| resolve(compound) })
    end

    def resolve(compound : Syntax::Compound) : Syntax::Compound
      compound.copy_with(simple_selectors: compound.simple_selectors.map { |simple_selector| resolve(simple_selector) })
    end

    private def resolve(simple_selector : SimpleSelector) : SimpleSelector
      simple_selector
    end

    private def resolve(logical : LogicalSelector) : SimpleSelector
      return logical if logical.sourced?

      logical.targeted.mapped { |path| resolve(path) }
    end

    private def resolve(position : PositionSelector) : SimpleSelector
      position.targeted
    end

    private def resolve(items : ItemsSelector) : SimpleSelector
      items.mapped { |inner| resolve(inner).as(SimpleSelector) }
    end
  end
end
