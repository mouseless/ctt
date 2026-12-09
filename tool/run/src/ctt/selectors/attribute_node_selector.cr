module Ctt::Selectors
  struct AttributeNodeSelector
    def bound(context : Functions::Context) : SimpleSelector
      return self unless computed?

      AttributeNodeSelector.new(name, position, simple_selectors.map(&.bound(context)), form)
    end

    def matches?(node : Trees::Node) : Bool
      node.related(name).any? { |target| simple_selectors.all?(&.at(target).matches?(target)) }
    end

    def failure(node : Trees::Node) : Miss
      explain(Miss.new.text("expected ").value(to_s), nil, node)
    end

    def tested(miss : Miss, held : String, node : Trees::Node) : Miss
      explain(miss, held, node)
    end

    private def explain(miss : Miss, held : String?, node : Trees::Node) : Miss
      path = held ? "#{held}'s #{name}" : name
      targets = node.related(name)
      if targets.empty?
        value(node).try { |value| return valued(miss, held ? "its #{path}" : name, node, value) }

        return miss.text(" but #{held ? "its #{held}" : "it"} has no #{name}")
      end

      return miss.text(" but no item of its #{path} passes") if targets.size > 1

      target = targets.first
      failed = simple_selectors.map(&.at(target)).find { |simple_selector| !simple_selector.matches?(target) }
      return failed.tested(miss, path, target) if failed.is_a?(AttributeReader)
      return failed.held_failure(miss, path, target) if failed.is_a?(IdSelector)

      miss.text(" but its #{path} is ").value(target.label)
    end

    private def value(node : Trees::Node) : Trees::Value?
      node.attribute_value(name) if node.node_type.attribute_named(name).try(&.holds_values?)
    end

    private def valued(miss : Miss, path : String, node : Trees::Node, value : Trees::Value) : Miss
      miss.text(" but #{path} is ").value(Transforming::History.named(node, name, value) || value.to_json)
    end
  end
end
