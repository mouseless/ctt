module Ctt::Syntax
  struct Value
    PICKING_CALLS = {Functions::Move::NAME, Functions::Remove::NAME}

    def names_key?(key : String) : Bool
      return args.any?(&.picks_key?(key)) if kind.call? && PICKING_CALLS.includes?(text)

      written_key.try(&.gives_key?(key)) != false
    end

    def written_key : Value?
      kind.name? ? args.first? : self.key
    end

    def gives_key?(key : String) : Bool
      kind.call? || auto? || text == key
    end

    protected def picks_key?(key : String) : Bool
      Functions::Move.id_selector(self).try { |id| return id.key?(key) }
      return false unless kind.call?
      return args.any?(&.picks_key?(key)) if Functions::Positioning::NEIGHBOURS.includes?(text)

      selectors.empty? || selectors.any? do |selector|
        id = Functions::Ending.new(selector).key.as?(Selectors::IdSelector)
        id.nil? || id.key?(key)
      end
    end
  end
end
