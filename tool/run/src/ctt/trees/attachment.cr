module Ctt::Trees
  struct Attachment
    getter anchor : Node
    getter attribute : String?
    getter value : Trees::Value?
    getter key : String?
    getter index : Int32?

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

    def held_key : String?
      key || value.try { |held| held.as_s? || held.to_json }
    end

    def entry_key : String
      held_key || anchor.id.text
    end
  end
end
