module Ctt::Selectors
  abstract struct ItemsSelector
    def match_node(node : Trees::Node) : Trees::Node?
      node
    end

    alias Tested = {Functions::Listed, Bool}

    @context : Box(Functions::Context)? = nil

    protected setter context : Box(Functions::Context)?

    def bound(context : Functions::Context) : SimpleSelector
      copy = dup
      copy.context = Box.new(context)

      copy
    end

    private def tested(node : Trees::Node) : Iterator(Tested)
      context = @context.try(&.object) || return ([] of Tested).each

      items(node, context).each.map { |item| {item, holds?(item, node, context)}.as(Tested) }
    end

    private def holds?(item : Functions::Listed, node : Trees::Node, context : Functions::Context) : Bool
      held = context.copy_with(item: item)

      Syntax::Compound.new(simple_selectors.map(&.bound(held)), position).matches?(node)
    end

    private def items(node : Trees::Node, context : Functions::Context) : Array(Functions::Listed)
      result = Declarations::Value.of(list).evaluate(context.testing(node.match_node || node))
      return result.nodes.map(&.as(Functions::Listed)) unless result.nodes.empty?

      value = result.value || return [] of Functions::Listed
      return [] of Functions::Listed if value.none?

      (value.as_a? || [value]).map(&.as(Functions::Listed))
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
      shown = failed.is_a?(Trees::Node) ? IdSelector.shown(failed) : failed.to_json

      Miss.new.text("expected ").value(to_s).text(" but ").value(shown).text(" doesn't match")
    end
  end
end
