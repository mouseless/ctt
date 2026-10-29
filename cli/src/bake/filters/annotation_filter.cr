require "./filter"

module Bake::Filters
  struct AnnotationFilter < Filter
    def matches?(member : Domain::Member) : Bool
      member.annotation_names.any? { |existing| Domain::Naming.matches?(name, existing) }
    end

    def failure(member : Domain::Member) : Miss
      miss = Miss.new.text("expected annotations to include ").value(to_s).text(" but it has ")
      names = member.annotation_names
      return miss.text("none") if names.empty?

      names.each_with_index do |existing, index|
        miss.text(", ") unless index.zero?
        miss.value(".#{Domain::Naming.kebab(existing)}")
      end

      miss
    end

    def to_s(io : IO) : Nil
      io << '.' << name
    end
  end
end
