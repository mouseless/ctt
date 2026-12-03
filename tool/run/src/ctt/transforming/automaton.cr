module Ctt::Transforming
  class Automaton
    alias Prefix = {Int32, Int32}

    NO_PREFIXES = Set(Prefix).new

    record State, id : Int32, matched : Set(Prefix), open : Set(Prefix)

    @selectors = [] of Syntax::Selector
    @by_rank = [] of Array(Int32)
    @ids = {} of {Set(Prefix), Set(Prefix)} => Int32

    def initialize(rules : Enumerable(Syntax::Rule))
      added = {} of {Position, Array(Syntax::Selector)} => Array(Int32)
      rules.each { |rule| @by_rank << (added[{rule.position, rule.selectors}] ||= add(rule.selectors)) }
    end

    def enter(node : Trees::Node, parent : State?) : State
      open = parent.try(&.open) || NO_PREFIXES
      copied = false
      matched = Set(Prefix).new
      parent.try &.matched.each do |prefix|
        selector, at = prefix
        next unless holds?(@selectors[selector].compounds[at], node)

        open, copied = open.dup, true unless copied
        open << prefix
        step(prefix, node, Syntax::Child, matched)
      end
      open.each { |prefix| step(prefix, node, Syntax::Descendant, matched) }
      @selectors.each_with_index { |selector, at| start(at, selector, node, matched) }
      key = {matched, open}

      State.new(@ids[key] ||= @ids.size, matched, open)
    end

    def matches?(state : State, rank : Int32) : Bool
      @by_rank[rank].any? do |selector|
        state.matched.includes?({selector, @selectors[selector].compounds.size - 1})
      end
    end

    private def start(at : Int32, selector : Syntax::Selector, node : Trees::Node, matched : Set(Prefix)) : Nil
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

    private def add(selectors : Array(Syntax::Selector)) : Array(Int32)
      selectors.map do |selector|
        @selectors << selector.structural

        @selectors.size - 1
      end
    end
  end
end
