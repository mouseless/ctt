module Ctt::Trees
  record None

  record Json, value : JSON::Any do
    def clone : Json
      Json.new(value.clone)
    end
  end

  struct Value
    alias Type = None | Json | Bool | Int64 | Float64 | String | Array(Value) | Hash(String, Value)

    def self.json(value : Value) : Value
      value.json? ? value : new(Json.new(JSON.parse(value.to_json)))
    end

    getter raw : Type

    def initialize(@raw : Type)
    end

    def none? : Bool
      raw.is_a?(None)
    end

    def json? : Bool
      raw.is_a?(Json)
    end

    def as_json? : JSON::Any?
      raw.as?(Json).try(&.value)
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

    def plain : Value
      case held = raw
      in Json                               then held.value.to_value
      in Array(Value)                       then Value.new(held.map(&.plain))
      in Hash(String, Value)                then Value.new(held.transform_values(&.plain))
      in None, Bool, Int64, Float64, String then self
      end
    end

    def to_json(json : JSON::Builder) : Nil
      case held = raw
      in None                                                            then json.null
      in Json                                                            then held.value.to_json(json)
      in Bool, Int64, Float64, String, Array(Value), Hash(String, Value) then held.to_json(json)
      end
    end

    def to_s(io : IO) : Nil
      case held = raw
      in None                                                            then nil
      in Json                                                            then held.value.to_s(io)
      in Bool, Int64, Float64, String, Array(Value), Hash(String, Value) then held.to_s(io)
      end
    end

    def inspect(io : IO) : Nil
      case held = raw
      in None                                                            then io << "none"
      in Json                                                            then held.value.inspect(io)
      in Bool, Int64, Float64, String, Array(Value), Hash(String, Value) then held.inspect(io)
      end
    end
  end

  NONE = Value.new(None.new)
end
