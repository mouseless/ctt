module Ctt::Attributes
  abstract struct CollectionShape
    def written(exported : JSON::Any) : JSON::Any
      exported
    end
  end

  struct PlusShape
    def written(exported : JSON::Any) : JSON::Any
      items = exported.as_a? || return exported
      return exported unless items.size == 1 && items.first.as_a?.nil?

      items.first
    end
  end
end
