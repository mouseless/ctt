module Ctt::Trees
  record None

  struct Value
    alias Type = None | Bool | Int64 | Float64 | String | Array(Value) | Hash(String, Value)

    getter raw : Type

    def initialize(@raw : Type)
    end

    def none? : Bool
      raw.is_a?(None)
    end

    def as_s? : String?
      raw.as?(String)
    end

    def as_i? : Int64?
      raw.as?(Int64)
    end

    def as_f? : Float64?
      raw.as?(Float64)
    end

    def as_bool? : Bool?
      raw.as?(Bool)
    end

    def as_a? : Array(Value)?
      raw.as?(Array(Value))
    end

    def as_h? : Hash(String, Value)?
      raw.as?(Hash(String, Value))
    end

    def as_s : String
      raw.as(String)
    end

    def as_a : Array(Value)
      raw.as(Array(Value))
    end

    def as_h : Hash(String, Value)
      raw.as(Hash(String, Value))
    end

    def items : Array(Value)?
      as_a? || as_h?.try(&.values)
    end

    def ==(other : Value) : Bool
      raw == other.raw
    end

    def ==(other) : Bool
      raw == other
    end

    def_hash raw

    def clone : Value
      Value.new(raw.clone)
    end

    def to_json(json : JSON::Builder) : Nil
      held = raw
      held.is_a?(None) ? json.null : held.to_json(json)
    end

    def to_s(io : IO) : Nil
      held = raw
      held.to_s(io) unless held.is_a?(None)
    end

    def inspect(io : IO) : Nil
      held = raw
      held.is_a?(None) ? io << "none" : held.inspect(io)
    end
  end

  NONE = Value.new(None.new)
end
