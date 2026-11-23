require "./simple_selector"
require "./attribute_reader"

module Ctt::Selectors
  struct ExtensionSelector < SimpleSelector
    include AttributeReader

    def matches?(node : Domain::Node) : Bool
      field = node.node_type.field(name)
      return false if field && !node.node_type.extension?(field)

      AttributeSelector.truthy?(node, name) || node.parent?(name)
    end

    def failure(node : Domain::Node) : Miss
      has(Miss.new.text("expected ").value(to_s).text(" but it has "), node)
    end

    def tested(miss : Miss, held : String, node : Domain::Node) : Miss
      has(miss.text(" but its #{held} has "), node)
    end

    private def has(miss : Miss, node : Domain::Node) : Miss
      return miss.text("no #{name}") unless node.node_type.mark?(name)

      marks = node.node_type.marks.select { |mark| AttributeSelector.truthy?(node, mark) }
      return miss.text("no marks") if marks.empty?

      marks.each_with_index do |mark, index|
        miss.text(", ") unless index.zero?
        miss.value(".#{Domain::Naming.kebab(mark)}")
      end

      miss
    end

    def to_s(io : IO) : Nil
      io << '.' << name
    end
  end
end
