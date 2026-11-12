require "./filter"

module Bake::Filters
  # `.entity`: the node has the mark, truthy as `[entity]` is, or the
  # parent its shadow attribute names.
  struct MarkFilter < Filter
    def matches?(node : Domain::Node) : Bool
      FieldFilter.truthy?(node.field(name)) || node.parent?(name)
    end

    # The miss lists the marks the node has instead; on a ref or a child
    # node, it says it has none.
    def failure(node : Domain::Node) : Miss
      miss = Miss.new.text("expected ").value(to_s).text(" but it has ")
      return miss.text("no #{name}") unless node.kind.mark?(name)

      marks = node.kind.marks.select { |mark| FieldFilter.truthy?(node.field(mark)) }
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
