require "./simple_selector"
require "./attribute_reader"

module Ctt::Selectors
  # `.entity`: the node has the mark, truthy as `[entity]` is, or the
  # parent its shadow attribute names.
  struct ExtensionSelector < SimpleSelector
    include AttributeReader

    # A node type holding primitive data in it is skipped, as a rule naming
    # no type skips one lacking it.
    def matches?(node : Domain::Node) : Bool
      field = node.node_type.field(name)
      return false if field && !node.node_type.extension?(field)

      AttributeSelector.truthy?(node, name) || node.parent?(name)
    end

    # The miss lists the marks the node has instead; on a ref or a child
    # node, it says it has none.
    def failure(node : Domain::Node) : Miss
      has(Miss.new.text("expected ").value(to_s).text(" but it has "), node)
    end

    # The same on the node an owner's attribute `held` reaches: `but its
    # target has no marks`.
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
