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
  end
end
