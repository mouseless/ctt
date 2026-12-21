module Ctt::Transforming
  class Automaton
    alias Prefix = {Int32, Int32}

    NO_PREFIXES = Set(Prefix).new

    record State, id : Int32, matched : Set(Prefix), open : Set(Prefix)

    @selectors = [] of Syntax::Selector
    @by_rank = [] of Array(Int32)
    @gates = [] of Array(Selectors::SimpleSelector)
    @starting = {} of {Int32, Int32, Bool} => Array(Int32)
    @ids = {} of {Set(Prefix), Set(Prefix)} => Int32
    @states = [] of State
    @opened = {} of {Int32, Array(Prefix)} => Set(Prefix)
    @matching = Set(Prefix).new
    @holding = [] of Prefix

    def initialize(rules : Enumerable(Syntax::Rule))
      added = {} of {Position, Array(Syntax::Selector)} => Array(Int32)
      rules.each { |rule| @by_rank << (added[{rule.position, rule.selectors}] ||= add(rule.selectors)) }
    end

    def enter(node : Trees::Node, parent : State?) : State
      matched = @matching.clear
      holding = @holding.clear
      parent.try &.matched.each do |prefix|
        selector, at = prefix
        compounds = @selectors[selector].compounds
        holding << prefix if at + 1 < compounds.size && compounds[at].holds?(node)
      end
      open = opened(parent, holding)
      holding.each { |prefix| step(prefix, node, Syntax::Child, matched) }
      open.each { |prefix| step(prefix, node, Syntax::Descendant, matched) }
      starting(node).each { |at| start(at, @selectors[at], node, matched) }
      @ids[{matched, open}]?.try { |id| return @states[id] }

      kept = matched.dup
      State.new(@states.size, kept, open).tap do |state|
        @ids[{kept, open}] = state.id
        @states << state
      end
    end

    def matches?(state : State, rank : Int32) : Bool
      @by_rank[rank].any? do |selector|
        state.matched.includes?({selector, @selectors[selector].compounds.size - 1})
      end
    end

    private def opened(parent : State?, holding : Array(Prefix)) : Set(Prefix)
      parent = parent || return NO_PREFIXES
      return parent.open if holding.empty?

      @opened[{parent.id, holding}]? || (@opened[{parent.id, holding.dup}] = descending(parent.open, holding))
    end

    private def descending(open : Set(Prefix), holding : Array(Prefix)) : Set(Prefix)
      added = holding.select do |prefix|
        selector, at = prefix
        @selectors[selector].compounds[at + 1].combinator.is_a?(Syntax::Descendant)
      end
      added.empty? ? open : open.dup.concat(added)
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

    private def add(selectors : Array(Syntax::Selector)) : Array(Int32)
      selectors.map do |selector|
        @selectors << selector.structural
        @gates << selector.compounds.first.simple_selectors.select { |simple| typed?(simple) }

        @selectors.size - 1
      end
    end

    private def starting(node : Trees::Node) : Array(Int32)
      key = {node.keyword_id, node.match_node.try(&.keyword_id) || -1, node.root?}

      @starting[key] ||= @selectors.each_index.select { |at| gated?(at, node) }.to_a
    end

    private def gated?(at : Int32, node : Trees::Node) : Bool
      @gates[at].all? do |simple|
        held = simple.match_node(node)
        held.nil? || simple.matches?(held)
      end
    end

    private def typed?(simple : Selectors::SimpleSelector) : Bool
      simple.is_a?(Selectors::TypeSelector) || simple.is_a?(Selectors::MemberSelector) ||
        simple.is_a?(Selectors::RootSelector)
    end
  end
end
