module Ctt::Attributes
  struct StringType
    def name : String
      NAME
    end

    def takes?(value : JSON::Any) : Bool
      value.raw.is_a?(String)
    end

    def empty : JSON::Any?
      JSON::Any.new("")
    end
  end
end
