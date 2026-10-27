require "./filter"

module Bake
  struct AnnotationFilter < Filter
    def matches?(member : Member) : Bool
      member.annotations.any? { |existing| Naming.matches?(name, existing.name) }
    end

    def failure(member : Member) : String
      return "has no annotations" if member.annotations.empty?

      "has #{member.annotations.map { |existing| Naming.kebab(existing.name) }.join(", ")}"
    end

    def to_s(io : IO) : Nil
      io << '.' << name
    end
  end
end
