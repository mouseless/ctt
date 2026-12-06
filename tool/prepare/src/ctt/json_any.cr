struct JSON::Any
  def to_value : Ctt::Trees::Value
    case held = raw
    in Nil                          then Ctt::Trees::NONE
    in Bool, Int64, Float64, String then Ctt::Trees::Value.new(held)
    in Array(JSON::Any)             then Ctt::Trees::Value.new(held.map(&.to_value))
    in Hash(String, JSON::Any)      then Ctt::Trees::Value.new(held.transform_values(&.to_value))
    end
  end
end
