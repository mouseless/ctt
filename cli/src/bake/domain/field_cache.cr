module Bake::Domain
  # The fields a node type found by name, kept beside it: a copy starts its
  # own, and two node types alike stay equal whatever each has found.
  class FieldCache
    getter found = {} of String => String?

    def ==(other : FieldCache) : Bool
      true
    end

    def hash(hasher)
      hasher
    end
  end
end
