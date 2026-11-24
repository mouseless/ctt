require "./simple_selector"
require "./attribute_reader"

module Ctt::Selectors
  struct ExtensionSelector < SimpleSelector
    include AttributeReader

    def matches?(node : Trees::Node) : Bool
      attribute = node.node_type.attribute_named(name)
      return false if attribute && !attribute.extension?

      AttributeSelector.truthy?(node, name) || node.parent?(name)
    end

    def failure(node : Trees::Node) : Miss
      has(Miss.new.text("expected ").value(to_s).text(" but it has "), node)
    end

    def tested(miss : Miss, held : String, node : Trees::Node) : Miss
      has(miss.text(" but its #{held} has "), node)
    end

    private def has(miss : Miss, node : Trees::Node) : Miss
      return miss.text("no #{name}") unless node.node_type.attribute_named(name).try(&.attribute_type.mark?)

      marks = node.node_type.attributes.values.select(&.attribute_type.mark?).map(&.key)
      marks.select! { |mark| AttributeSelector.truthy?(node, mark) }
      return miss.text("no marks") if marks.empty?

      marks.each_with_index do |mark, index|
        miss.text(", ") unless index.zero?
        miss.value(".#{mark.naming.kebab}")
      end

      miss
    end

    def to_s(io : IO) : Nil
      io << '.' << name
    end
  end
end
