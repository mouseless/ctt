module Ctt::Functions
  struct AsBoolean
    def name : String
      NAME
    end

    def effect : String
      TRIES
    end

    def taken : Array(Attributes::DataType)
      [Attributes::StringType.new, Attributes::BooleanType.new] of Attributes::DataType
    end

    def gives : Attributes::DataType
      Attributes::BooleanType.new
    end
  end
end
