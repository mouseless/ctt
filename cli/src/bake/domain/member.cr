module Bake::Domain
  class Member
    getter kind : MemberKind
    getter name : String
    getter owner : Member?
    getter annotations = [] of Annotation
    getter children = [] of Member

    def initialize(@kind : MemberKind, @name : String, @owner : Member? = nil)
    end

    def label : String
      "#{kind.keyword} #{path}"
    end

    def path : String
      owner_path = owner.try(&.path)
      owner_path ? "#{owner_path}.#{name}" : name
    end

    def add(new_annotation : Annotation) : Nil
      remove(new_annotation.name)
      annotations << new_annotation
    end

    def remove(name : String) : Nil
      annotations.reject! { |existing| existing.name == name }
    end

    def self_and_descendants : Array(Member)
      [self] + children.flat_map(&.self_and_descendants)
    end
  end
end
