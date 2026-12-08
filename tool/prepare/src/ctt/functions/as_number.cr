module Ctt::Functions
  struct AsNumber
    def name : String
      NAME
    end

    def effect : String
      TRIES
    end

    def taken : Array(Attributes::DataType)
      [Attributes::StringType.new, Attributes::NumberType.new] of Attributes::DataType
    end

    def gives : Attributes::DataType
      Attributes::NumberType.new
    end
  end
end
