module Ctt::Attributes
  abstract struct CollectionShape
    def written(held : Exports::Exported::Held) : Exports::Exported::Held
      held
    end
  end

  struct PlusShape
    def written(held : Exports::Exported::Held) : Exports::Exported::Held
      items = held.is_a?(Trees::Value) ? held.plain.as_a? : held.as?(Trees::Items).try(&.all.map(&.given))
      return held unless items && items.size == 1

      only = items.first
      only.is_a?(Trees::Value) && only.plain.as_a? ? held : only
    end
  end
end
