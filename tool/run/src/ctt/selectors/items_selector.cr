module Ctt::Selectors
  abstract struct ItemsSelector
    def match_node(node : Trees::Node) : Trees::Node?
      node
    end

    alias Tested = {Trees::Item, Bool}

    @context : Functions::Applying? = nil

    @itemized = {} of String => Array(SimpleSelector)?

    protected setter context : Functions::Applying?

    protected def simple_selectors=(@simple_selectors : Array(SimpleSelector))
      @itemized = {} of String => Array(SimpleSelector)?
    end

    def bound(context : Functions::Context) : SimpleSelector
      copy = dup
      copy.context = Functions::Applying.new(context)

      copy
    end

    private def tested(node : Trees::Node) : Iterator(Tested)
      applying = @context || return ([] of Tested).each
      context = applying.context

      items(node, applying).each.map { |item| {item, holds?(item, node, context)}.as(Tested) }
    end

    private def holds?(item : Trees::Item, node : Trees::Node, context : Functions::Context) : Bool
      settled(item).try { |settled| return Syntax::Compound.new(settled, position).matches?(node) }
      held = context.copy_with(item: item)

      Syntax::Compound.new(simple_selectors, position).matches?(node, held)
    end

    private def settled(item : Trees::Item) : Array(SimpleSelector)?
      text = item.text
      return nil unless text && item.is_a?(Trees::Entry) && item.key.nil?

      @itemized.fetch(text) do
        settled = simple_selectors.map(&.settled_on(item.value))
        @itemized[text] = (settled.compact if settled.all?)
      end
    end

    private def items(node : Trees::Node, applying : Functions::Applying) : Array(Trees::Item)
      Declarations::Value.of(list).evaluate(applying.testing(node.match_node || node)).listed
    end
  end

  struct SomeSelector
    def matches?(node : Trees::Node) : Bool
      tested(node).any?(&.[1])
    end

    def failure(node : Trees::Node) : Miss
      Miss.new.text("expected ").value(to_s).text(" but no item matches")
    end
  end

  struct EverySelector
    def matches?(node : Trees::Node) : Bool
      tested(node).all?(&.[1])
    end

    def failure(node : Trees::Node) : Miss
      failed = tested(node).find { |_, held| !held }.try(&.[0])
      entry = failed.as?(Trees::Entry)
      shown = entry ? (entry.pair || entry.value).to_json : IdSelector.shown(failed.as(Trees::Node))

      Miss.new.text("expected ").value(to_s).text(" but ").value(shown).text(" doesn't match")
    end
  end
end
