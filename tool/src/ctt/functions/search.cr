module Ctt::Functions
  module Search
    def self.nodes(selector : Syntax::Selector, context : Context) : Array(Domain::Node)
      compounds = selector.compounds
      from = compounds.any?(&.ampersand) ? context.ampersand : context.node
      steps = compounds.first.ampersand && bare?(compounds.first) ? compounds[1..] : compounds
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
