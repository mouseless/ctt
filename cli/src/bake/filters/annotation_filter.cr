require "./filter"

module Bake::Filters
  # `.entity`, or `:annotation(ui-route[path])` with filters on the
  # annotation's own properties.
  struct AnnotationFilter < Filter
    PSEUDO = "annotation"

    getter filters : Array(FieldFilter)

    def initialize(name : String, position : Position, @filters : Array(FieldFilter) = [] of FieldFilter)
      super(name, position)
    end

    def matches?(node : Domain::Node) : Bool
      return node.annotated?(id) if filters.empty?

      node.annotations(id).any? { |entry| filters.all?(&.matches?(entry.properties)) }
    end

    def failure(node : Domain::Node) : Miss
      entry = node.annotations(id).first?
      return missing(node) unless entry

      filters.find { |filter| !filter.matches?(entry.properties) }.not_nil!.failure(entry.properties, ".#{name}")
    end

    def to_s(io : IO) : Nil
      return io << '.' << name if filters.empty?

      io << ':' << PSEUDO << '(' << name
      filters.each(&.to_s(io))
      io << ')'
    end

    private def missing(node : Domain::Node) : Miss
      miss = Miss.new.text("expected annotations to include ").value(".#{name}").text(" but it has ")
      names = node.annotation_names
      return miss.text("none") if names.empty?

      names.each_with_index do |existing, index|
        miss.text(", ") unless index.zero?
        miss.value(".#{Domain::Naming.kebab(existing)}")
      end

      miss
    end
  end
end
