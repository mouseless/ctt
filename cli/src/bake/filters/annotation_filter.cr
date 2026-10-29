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

    def matches?(member : Domain::Member) : Bool
      return member.annotation_ids.includes?(id) if filters.empty?

      entries(member).any? { |entry| filters.all?(&.matches?(entry.as_h)) }
    end

    def failure(member : Domain::Member) : Miss
      entry = entries(member).first?
      return missing(member) unless entry

      filters.find { |filter| !filter.matches?(entry.as_h) }.not_nil!.failure(entry.as_h, ".#{name}")
    end

    def to_s(io : IO) : Nil
      return io << '.' << name if filters.empty?

      io << ':' << PSEUDO << '(' << name
      filters.each(&.to_s(io))
      io << ')'
    end

    # The member's annotations with this name; ids and entries line up.
    private def entries(member : Domain::Member) : Array(JSON::Any)
      entries = [] of JSON::Any
      member.annotations.each_with_index { |entry, at| entries << entry if member.annotation_ids[at] == id }

      entries
    end

    private def missing(member : Domain::Member) : Miss
      miss = Miss.new.text("expected annotations to include ").value(".#{name}").text(" but it has ")
      names = member.annotation_names
      return miss.text("none") if names.empty?

      names.each_with_index do |existing, index|
        miss.text(", ") unless index.zero?
        miss.value(".#{Domain::Naming.kebab(existing)}")
      end

      miss
    end
  end
end
