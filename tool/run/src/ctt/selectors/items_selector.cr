module Ctt::Selectors
  abstract class ItemsSelector
    def match_node(node : Trees::Node) : Trees::Node?
      node
    end

    private class Kept
      getter settled = {} of String => Array(SimpleSelector)?
      property list : Array(Trees::Value)? = nil
      property items = [] of Trees::Item
    end

    @context : Functions::Applying? = nil

    private getter kept : Kept { Kept.new }

    protected setter context : Functions::Applying?

    protected def simple_selectors=(@simple_selectors : Array(SimpleSelector))
      @kept = nil
    end

    def bound(context : Functions::Context) : SimpleSelector
      kept
      copy = dup
      copy.context = Functions::Applying.new(context)

      copy
    end

    private def holds?(item : Trees::Item, node : Trees::Node) : Bool
      settled(item).try { |settled| return Syntax::Compound.new(settled, position).matches?(node) }
      held = @context.not_nil!.context.copy_with(item: item)

      Syntax::Compound.new(simple_selectors, position).matches?(node, held)
    end

    private def settled(item : Trees::Item) : Array(SimpleSelector)?
      text = item.text
      return nil unless text && item.is_a?(Trees::Entry) && item.key.nil?

      kept.settled.fetch(text) do
        settled = simple_selectors.map(&.settled_on(item.value))
        kept.settled[text] = (settled.compact if settled.all?)
      end
    end

    private def items(node : Trees::Node) : Array(Trees::Item)
      applying = @context || return [] of Trees::Item

      result = operand.declared.evaluate(applying.testing(node.match_node || node))
      list = result.value.try(&.as_a?) unless result.held
      return result.listed unless list && result.nodes.empty?

      unless list.same?(kept.list)
        kept.items = result.listed
        kept.list = list
      end

      kept.items
    end
  end

  class SomeSelector
    def matches?(node : Trees::Node) : Bool
      items(node).any? { |item| holds?(item, node) }
    end

    def failure(node : Trees::Node) : Miss
      Miss.new.text("expected ").value(to_s).text(" but no item matches")
    end
  end

  class EverySelector
    def matches?(node : Trees::Node) : Bool
      items(node).all? { |item| holds?(item, node) }
    end

    def failure(node : Trees::Node) : Miss
      failed = items(node).find { |item| !holds?(item, node) }
      entry = failed.as?(Trees::Entry)
      shown = entry ? (entry.pair || entry.value).to_json : IdSelector.shown(failed.as(Trees::Node))

      Miss.new.text("expected ").value(to_s).text(" but ").value(shown).text(" doesn't match")
    end
  end
end
