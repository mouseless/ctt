module Bake
  record Rule, selectors : Array(Selector), declarations : Array(Declaration), position : Position, reason : String? do
    def text : String
      selectors.map(&.text).join(", ")
    end

    def matches?(member : Member) : Bool
      selectors.any?(&.matches?(member))
    end

    def failure(member : Member) : String?
      return nil if matches?(member)

      selectors.first.failure(member)
    end
  end
end
