module Ctt::Trees
  class Entry
    property attachment : Attachment? = nil

    def_equals_and_hash value, key, place, part, attachment

    def pair : {String, Value}?
      key.try { |named| {named, value} }
    end

    def given : Value | Node
      value
    end

    def text : String?
      value.as_s?
    end

    def whole : Int64?
      value.as_i? || value.as_f?.try { |number| number.to_i64 if number == number.to_i64 }
    end

    def shown_type : String
      Attributes::DataType.shown(value)
    end

    def written : String
      value.to_json
    end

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

    def picked_by?(compound : Syntax::Compound, place : {Int32, Int32}, holder : Node? = nil) : Bool
      compound.key?(held_key, holder, place)
    end

    def attached_as(owner : Node, attribute_key : String, at : Int32) : Attachment
      Attachment.new(owner, attribute_key, value, key: key, index: (at unless key))
    end
  end
end
