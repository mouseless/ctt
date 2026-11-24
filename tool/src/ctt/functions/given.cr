module Ctt::Functions
  enum GivenShape
    Value
    List
    Hash
    Entry
  end

  record Given, node : String? = nil, values : Array(String)? = nil, shape : GivenShape = GivenShape::Value,
    either : Bool = false, several : Bool = false do
    NODE  = "node"
    VALUE = "a value"
    ENTRY = "a hash entry"

    def self.nodes(keyword : String) : Given
      Given.new(node: keyword)
    end

    def self.values(types : Array(String), shape : GivenShape = GivenShape::Value) : Given
      Given.new(values: types, shape: shape)
    end

    def self.either : Given
      Given.new(either: true)
    end

    def reaches_nodes? : Bool
      !node.nil? || either
    end

    def only_values? : Bool
      node.nil? && !either
    end

    def shown : String
      node.try { |keyword| return Domain::Naming.article(keyword) }
      return "a node or a value" unless values

      shown_values
    end

    def shown_item : String
      values.try(&.first?).try { |type| Domain::Naming.article(type) } || VALUE
    end

    def shown_values : String
      case shape
      in .list?  then "a list"
      in .hash?  then "a hash"
      in .entry? then ENTRY
      in .value? then shown_item
      end
    end
  end
end
