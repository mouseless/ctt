module Ctt::Domain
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
