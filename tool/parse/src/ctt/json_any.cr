struct JSON::Any
  def to_value(null : Ctt::Trees::Value = Ctt::Trees::NONE) : Ctt::Trees::Value
    case held = raw
    in Nil                          then null
    in Bool, Int64, Float64, String then Ctt::Trees::Value.new(held)
    in Array(JSON::Any)             then Ctt::Trees::Value.new(held.map(&.to_value(null)))
    in Hash(String, JSON::Any)      then Ctt::Trees::Value.new(held.transform_values(&.to_value(null)))
    end
  end
end
