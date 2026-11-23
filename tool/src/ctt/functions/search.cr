module Ctt::Functions
  module Search
    def self.nodes(selector : Syntax::Selector, context : Context) : Array(Domain::Node)
      compounds = selector.compounds
      if compounds.first.root? && compounds.size > 1
        root = context.root || return [] of Domain::Node
        return [] of Domain::Node unless compounds.first.matches?(root)
        first = compounds[1]
        reached = context.index.try(&.reaching(first)) if first.combinator.is_a?(Syntax::Descendant)
        return steps(compounds[1..], root, selector) unless reached

        frontier = reached.select { |node| node.attached? && first.matches?(node) }
        rest = compounds[2..]
        return walk(selector, root) unless rest.each_with_index.all? { |step, at| stepped?(step, at == rest.size - 1) }

        return rest.reduce(frontier) { |found, step| step(found, step) }
      end

      from = compounds.any?(&.ampersand) ? context.ampersand : context.node
      steps = compounds.first.ampersand && bare?(compounds.first) ? compounds[1..] : compounds
      steps(steps, from, selector)
    end

    private def self.steps(
      steps : Array(Syntax::Compound),
      from : Domain::Node,
      selector : Syntax::Selector,
    ) : Array(Domain::Node)
      return walk(selector, from) unless steps.each_with_index.all? { |step, at| stepped?(step, at == steps.size - 1) }

      steps.reduce([from]) { |frontier, step| step(frontier, step) }
    end

    private def self.bare?(compound : Syntax::Compound) : Bool
      compound.simple_selectors.empty? && compound.pseudo_node.nil?
    end

    private def self.stepped?(step : Syntax::Compound, last : Bool) : Bool
      return false if step.ampersand || step.combinator.is_a?(Syntax::Cross)

      last || step.pseudo_node.nil?
    end

    private def self.step(frontier : Array(Domain::Node), step : Syntax::Compound) : Array(Domain::Node)
      found = [] of Domain::Node
      frontier.each do |node|
        if step.combinator.is_a?(Syntax::Child)
          candidates(node, step).each { |child| found << child if child.attached? && step.matches?(child) }
        else
          node.each_descendant { |below| found << below if below.attached? && step.matches?(below) }
        end
      end

      frontier.size > 1 ? found.uniq! : found
    end

    private def self.candidates(node : Domain::Node, step : Syntax::Compound) : Array(Domain::Node)
      id = step.find(Selectors::IdSelector)
      return node.children if id.nil? || id.exact? || id.prefix?

      node.children_keyed(id.id)
    end

    private def self.walk(selector : Syntax::Selector, from : Domain::Node) : Array(Domain::Node)
      found = [] of Domain::Node
      from.each_descendant { |node| found << node if node.attached? && selector.matches?(node, from) }

      found
    end
  end
end
