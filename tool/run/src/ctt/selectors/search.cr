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
      if compounds.first.root?
        root = @root || Functions::Context.top(node)
        return [] of Trees::Node unless compounds.first.matches?(root)
        return [root] if compounds.size == 1
        return held(selector, root) if compounds.first.pseudo_node

        index = @index
        return crossed(index, selector, root) if index && selector.crosses? && narrow?(compounds.last)

        first = compounds[1]
        reached = @index.try(&.reaching(first)) if first.combinator.is_a?(Syntax::Descendant)
        return steps(compounds[1..], root, selector) unless reached

        return walk(selector, root) unless stepped_all?(compounds[1..])

        frontier = reached.select { |found| !found.removed? && first.matches?(found) }

        return follow(frontier, compounds, 2, selector)
      end

      if compounds.first.scope?
        scope = compounds.first.find(ScopeSelector).try(&.node) || node
        own = compounds.first.simple_selectors.reject(ScopeSelector)
        return [] of Trees::Node unless own.all?(&.matches?(scope))
        return walk(selector, scope.owner || scope) if compounds.first.pseudo_node || sibling?(compounds[1]?)

        return steps(compounds[1..], scope, Syntax::Selector.new(compounds[1..], selector.text))
      end

      start = compounds.any?(&.ampersand) ? ampersand : node
      return walk(pinned(selector, start), start.owner || start) if compounds.first.ampersand && sibling?(compounds[1]?)

      steps = compounds.first.ampersand && bare?(compounds.first) ? compounds[1..] : compounds
      steps(steps, start, selector)
    end

    private def steps(
      steps : Array(Syntax::Compound),
      from : Trees::Node,
      selector : Syntax::Selector,
    ) : Array(Trees::Node)
      return walk(selector, from) unless stepped_all?(steps)

      follow([from], steps, crossed_from_start?(steps) ? 1 : 0, selector)
    end

    private def follow(
      frontier : Array(Trees::Node),
      steps : Array(Syntax::Compound),
      first : Int32,
      selector : Syntax::Selector,
    ) : Array(Trees::Node)
      (first...steps.size).reduce(frontier) do |found, at|
        step = steps[at]
        step.combinator.is_a?(Syntax::Cross) ? cross(found, steps[at - 1], step, selector) : step(found, step)
      end
    end

    private def crossed_from_start?(steps : Array(Syntax::Compound)) : Bool
      first = steps.first? || return false

      return false unless first.simple_selectors.empty? && !first.pseudo_node.nil?

      steps[1]?.try(&.combinator.is_a?(Syntax::Cross)) || false
    end

    private def stepped_all?(steps : Array(Syntax::Compound)) : Bool
      steps.each_with_index.all? { |step, at| stepped?(step, at, steps[at + 1]?) }
    end

    private def pinned(selector : Syntax::Selector, start : Trees::Node) : Syntax::Selector
      first = selector.compounds.first
      scope = ScopeSelector.new(first.position).from(start)
      placed = first.copy_with(simple_selectors: [scope.as(SimpleSelector)] + first.simple_selectors, ampersand: nil)

      Syntax::Selector.new([placed] + selector.compounds[1..], selector.text)
    end

    private def sibling?(compound : Syntax::Compound?) : Bool
      compound.try(&.combinator.is_a?(Syntax::Sibling)) || false
    end

    private def narrow?(compound : Syntax::Compound) : Bool
      !compound.find(IdSelector).nil?
    end

    private def bare?(compound : Syntax::Compound) : Bool
      compound.simple_selectors.empty? && compound.pseudo_node.nil?
    end

    private def stepped?(step : Syntax::Compound, at : Int32, following : Syntax::Compound?) : Bool
      return false if step.ampersand || step.combinator.is_a?(Syntax::Sibling)
      return false if at == 0 && step.combinator.is_a?(Syntax::Cross)

      following.nil? || step.pseudo_node.nil? || following.combinator.is_a?(Syntax::Cross)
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

    private def cross(
      frontier : Array(Trees::Node),
      crossed : Syntax::Compound,
      step : Syntax::Compound,
      selector : Syntax::Selector,
    ) : Array(Trees::Node)
      part = crossed.pseudo_node || return [] of Trees::Node
      found = [] of Trees::Node
      frontier.each do |node|
        node.crossed_to(part.name).each do |target|
          found << target if !target.removed? && step.matches?(target) && selector.placed?(part, node, target)
        end
      end

      found.uniq!
    end

    private def candidates(node : Trees::Node, step : Syntax::Compound) : Array(Trees::Node)
      id = step.find(IdSelector)
      return node.children if id.nil? || id.exact? || id.prefix?

      node.children_keyed(id.id)
    end

    private def held(selector : Syntax::Selector, from : Trees::Node) : Array(Trees::Node)
      compounds = selector.compounds
      holder = compounds.first
      step = compounds[1]?
      return walk(selector, from) unless step && step.combinator.is_a?(Syntax::Child) && stepped_all?(compounds[1..])

      part = holder.pseudo_node || return walk(selector, from)
      held = from.children_of(from.node_type.value_key(part.name))
      frontier = held.select { |child| !child.removed? && holder.holds?(child) && step.matches?(child) }

      follow(frontier, compounds, 2, selector)
    end

    private def walk(selector : Syntax::Selector, from : Trees::Node) : Array(Trees::Node)
      index = @index
      return crossed(index, selector, from) if index && selector.crosses?

      walked = selector.crosses? ? @root || Functions::Context.top(from) : from
      found = [] of Trees::Node
      walked.each_descendant { |node| found << node if !node.removed? && selector.matches?(node, from) }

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
