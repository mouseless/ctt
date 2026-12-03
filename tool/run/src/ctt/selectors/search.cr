module Ctt::Selectors
  struct Search
    def initialize(@index : Transforming::NodeIndex? = nil, @root : Trees::Node? = nil)
    end

    def hits(rule : Syntax::Rule) : Array(Trees::Node)
      index = @index || return [] of Trees::Node

      index.candidates(rule.selectors).select { |node| rule.matches?(node) }
    end

    def hits(selector : Syntax::Selector) : Array(Trees::Node)
      index = @index || return [] of Trees::Node

      index.candidates([selector]).select { |node| !node.removed? && selector.matches?(node) }
    end

    def from(selector : Syntax::Selector, node : Trees::Node, ampersand : Trees::Node = node) : Array(Trees::Node)
      compounds = selector.compounds
      if compounds.first.root? && compounds.size > 1
        root = @root || Functions::Context.top(node)
        return [] of Trees::Node unless compounds.first.matches?(root)
        first = compounds[1]
        reached = @index.try(&.reaching(first)) if first.combinator.is_a?(Syntax::Descendant)
        return steps(compounds[1..], root, selector) unless reached

        return walk(selector, root) unless stepped_all?(compounds[1..])

        frontier = reached.select { |found| !found.removed? && first.matches?(found) }

        return compounds[2..].reduce(frontier) { |found, step| step(found, step) }
      end

      if compounds.first.scope?
        scope = compounds.first.find(ScopeSelector).try(&.node) || node
        own = compounds.first.simple_selectors.reject(ScopeSelector)
        return [] of Trees::Node unless own.all?(&.matches?(scope))

        return steps(compounds[1..], scope, Syntax::Selector.new(compounds[1..], selector.text))
      end

      start = compounds.any?(&.ampersand) ? ampersand : node
      steps = compounds.first.ampersand && bare?(compounds.first) ? compounds[1..] : compounds
      steps(steps, start, selector)
    end

    private def steps(
      steps : Array(Syntax::Compound),
      from : Trees::Node,
      selector : Syntax::Selector,
    ) : Array(Trees::Node)
      return walk(selector, from) unless stepped_all?(steps)

      steps.reduce([from]) { |frontier, step| step(frontier, step) }
    end

    private def stepped_all?(steps : Array(Syntax::Compound)) : Bool
      steps.each_with_index.all? { |step, at| stepped?(step, at == steps.size - 1) }
    end

    private def bare?(compound : Syntax::Compound) : Bool
      compound.simple_selectors.empty? && compound.pseudo_node.nil?
    end

    private def stepped?(step : Syntax::Compound, last : Bool) : Bool
      return false if step.ampersand || step.combinator.is_a?(Syntax::Cross | Syntax::Sibling)

      last || step.pseudo_node.nil?
    end

    private def step(frontier : Array(Trees::Node), step : Syntax::Compound) : Array(Trees::Node)
      found = [] of Trees::Node
      frontier.each do |node|
        if step.combinator.is_a?(Syntax::Child)
          candidates(node, step).each { |child| found << child if !child.removed? && step.matches?(child) }
        else
          node.each_descendant { |below| found << below if !below.removed? && step.matches?(below) }
        end
      end

      frontier.size > 1 ? found.uniq! : found
    end

    private def candidates(node : Trees::Node, step : Syntax::Compound) : Array(Trees::Node)
      id = step.find(IdSelector)
      return node.children if id.nil? || id.exact? || id.prefix?

      node.children_keyed(id.id)
    end

    private def walk(selector : Syntax::Selector, from : Trees::Node) : Array(Trees::Node)
      index = @index
      return crossed(index, selector, from) if index && selector.crosses?

      found = [] of Trees::Node
      from.each_descendant { |node| found << node if !node.removed? && selector.matches?(node, from) }

      found
    end

    private def crossed(
      index : Transforming::NodeIndex,
      selector : Syntax::Selector,
      from : Trees::Node,
    ) : Array(Trees::Node)
      index.candidates([selector]).select { |node| !node.removed? && selector.matches?(node, from) }
    end
  end
end
