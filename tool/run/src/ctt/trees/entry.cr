module Ctt::Trees
  struct Entry
    property attachment : Attachment? = nil

    def held_key : String
      key || value.as_s? || value.to_json
    end

    def keyed_by?(id : Selectors::IdSelector) : Bool
      key.try { |found| id.key?(found) } || false
    end

    def ranked_among : Node?
      nil
    end

    def placed_by?(position : Selectors::PositionSelector, ranked : Set(UInt64), at : Int32, size : Int32) : Bool
      position.at?(at, size)
    end

    def picked_by?(compound : Syntax::Compound, holder : Node? = nil) : Bool
      compound.key?(held_key, holder)
    end

    def attached_as(owner : Node, attribute_key : String, at : Int32) : Attachment
      Attachment.new(owner, attribute_key, value, key: key, index: (at unless key))
    end
  end
end
