require "./filter"

module Bake::Filters
  # `[base.entity]`, `[method#update]`, `[property-type[is-enum]]`: the node
  # a field references, its child node, one item of its list, or the nearest
  # owner of that kind, filtered like a node, brackets included.
  struct ReferenceFilter < Filter
    getter filters : Array(Filter)

    def initialize(name : String, position : Position, @filters : Array(Filter))
      super(name, position)
    end

    def matches?(node : Domain::Node) : Bool
      node.related(name).any? { |target| filters.all?(&.matches?(target)) }
    end

    def failure(node : Domain::Node) : Miss
      miss = Miss.new.text("expected ").value(to_s)
      targets = node.related(name)
      return miss.text(" but it has no #{name}") if targets.empty?
      return miss.text(" but its #{name} is ").value(targets.first.label) if targets.size == 1

      miss.text(" but no item of its #{name} passes")
    end

    def to_s(io : IO) : Nil
      io << '[' << name
      filters.each(&.to_s(io))
      io << ']'
    end
  end
end
