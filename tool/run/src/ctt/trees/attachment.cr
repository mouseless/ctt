module Ctt::Trees
  class Attachment
    getter anchor : Node
    getter attribute : String?
    getter value : Trees::Value?
    getter key : String?
    getter index : Int32?

    def_equals_and_hash anchor, attribute, value, key, index

    def initialize(
      @anchor : Node,
      @attribute : String? = nil,
      @value : Trees::Value? = nil,
      @key : String? = nil,
      @index : Int32? = nil,
    )
    end

    def entry : {String, Trees::Value}?
      held = value || return nil
      named = key || return nil

      {named, held}
    end

    def item(keyed : Bool = true) : Item
      value.try { |held| Entry.new(held, (key if keyed)) } || anchor
    end

    def identity(keyed : Bool) : String | Trees::Value | Node
      (key if keyed) || value || anchor
    end

    def held_key : String?
      key || value.try { |held| held.as_s? || held.to_json }
    end

    def keyed_by?(id : Selectors::IdSelector) : Bool
      held_key.try { |found| id.key?(found) } || false
    end

    def ranked_among : Node
      anchor
    end

    def placed_by?(position : Selectors::PositionSelector, ranked : Set(UInt64), at : Int32, size : Int32) : Bool
      return position.at?(at, size) if attribute

      ranked.includes?(anchor.object_id)
    end

    def picked_by?(compound : Syntax::Compound, place : {Int32, Int32}, holder : Node? = nil) : Bool
      held_key.try { |found| return compound.key?(found, holder || anchor, place) }

      compound.matches?(anchor)
    end

    def entry_key : String
      held_key || anchor.id.text
    end

    def value_for(taking : Attributes::Attribute) : Trees::Value?
      held = value || return nil
      types = taking.flat_types
      types = types.reject(Attributes::EnumType) if text?

      held if Attributes::DataType.takes?(types, held)
    end

    private def text? : Bool
      key = attribute || return false
      return false unless value.try(&.as_s?)

      !anchor.node_type.attribute(key).try(&.holds_names?)
    end
  end
end
