module Ctt::Transforming
  class Automaton
    alias Prefix = {Int32, Int32}

    record State, id : Int32, matched : Set(Prefix), open : Set(Prefix)

    @selectors = [] of Syntax::Selector
    @crossing = Set(Int32).new
    @by_rule = {} of Position => Array(Int32)
    @ids = {} of {Set(Prefix), Set(Prefix)} => Int32

    def initialize(rules : Enumerable(Syntax::Rule))
      rules.each do |rule|
        @by_rule[rule.position] ||= rule.selectors.map do |selector|
          at = @selectors.size
          @selectors << selector
          @crossing << at if selector.compounds.any?(&.combinator.is_a?(Syntax::Cross))

          at
        end
      end
    end

    def enter(node : Trees::Node, parent : State?) : State
      open = parent.try(&.open.dup) || Set(Prefix).new
      matched = Set(Prefix).new
      parent.try &.matched.each do |prefix|
        selector, at = prefix
        next unless holds?(@selectors[selector].compounds[at], node)

        open << prefix
        step(prefix, node, Syntax::Child, matched)
      end
      open.each { |prefix| step(prefix, node, Syntax::Descendant, matched) }
      @selectors.each_with_index { |selector, at| start(at, selector, node, matched) }
      key = {matched, open}

      State.new(@ids[key] ||= @ids.size, matched, open)
    end

    def matches?(state : State, rule : Syntax::Rule, node : Trees::Node) : Bool
      (@by_rule[rule.position]? || return rule.matches?(node)).any? do |selector|
        next @selectors[selector].matches?(node) if @crossing.includes?(selector)

        state.matched.includes?({selector, @selectors[selector].compounds.size - 1})
      end
    end

    private def start(at : Int32, selector : Syntax::Selector, node : Trees::Node, matched : Set(Prefix)) : Nil
      return if @crossing.includes?(at)

      first = selector.compounds.first
      if first.combinator.is_a?(Syntax::Child)
        owner = node.owner
        return unless owner.nil? || owner.root?
      end
      matched << {at, 0} if first.matches?(node)
    end

    private def step(
      prefix : Prefix,
      node : Trees::Node,
      combinator : Syntax::Child.class | Syntax::Descendant.class,
      matched : Set(Prefix),
    ) : Nil
      selector, at = prefix
      return if @crossing.includes?(selector)

      compounds = @selectors[selector].compounds
      following = compounds[at + 1]? || return
      return unless following.combinator.class == combinator

      matched << {selector, at + 1} if following.matches?(node)
    end

    private def holds?(compound : Syntax::Compound, node : Trees::Node) : Bool
      part = compound.pseudo_node || return true

      held = node.attribute.try { |attribute| attribute.naming.same?(part.name) } || false
      return held if part.simple_selectors.empty?

      held && Syntax::Compound.new(part.simple_selectors, part.position).matches?(node)
    end
  end
end
