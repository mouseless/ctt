module Ctt::Functions
  struct AsString
    def name : String
      NAME
    end

    def effect : String
      "gives it as text"
    end

    def names? : Bool
      true
    end

    def taken : Array(Attributes::DataType)
      [Attributes::NumberType.new, Attributes::BooleanType.new, Attributes::StringType.new] of Attributes::DataType
    end

    def gives : Attributes::DataType
      Attributes::StringType.new
    end
  end
end
