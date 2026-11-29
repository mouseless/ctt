module Ctt::Trees
  struct Attachment
    getter anchor : Node
    getter attribute : String?
    getter value : JSON::Any?
    getter key : String?
    getter index : Int32?

    def initialize(
      @anchor : Node,
      @attribute : String? = nil,
      @value : JSON::Any? = nil,
      @key : String? = nil,
      @index : Int32? = nil,
    )
    end

    def entry : {String, JSON::Any}?
      held = value || return nil
      named = key || return nil

      {named, held}
    end

    def held_key : String?
      key || value.try { |held| held.as_s? || held.to_json }
    end
  end
end
