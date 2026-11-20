require "./function"

module Ctt::Functions
  # `keys(attr(texts))`: a hash's keys, in order, as JavaScript's
  # `Object.keys`.
  struct Keys < ValueFunction
    NAME = "keys"

    def arguments : Range(Int32, Int32)
      1..1
    end

    def calls : Enumerable(String)
      {Attr::NAME}
    end

    def check(call : Syntax::Value, node_type : Domain::NodeType?, schema : Domain::Schema?) : Nil
      call.args.each do |argument|
        Functions.unbuilt(call) unless argument.kind.call?

        Functions.check_value(argument, node_type, schema)
        given = node_type.try { |known| schema.try { |read| Functions.given(argument, known, read) } } || next
        raise KeysOfHashError.new(argument.position, given.shown) unless given.shape.hash?
      end
    end

    def given(call : Syntax::Value, node_type : Domain::NodeType, schema : Domain::Schema) : Given?
      Given.new([Domain::Schema::STRING_TYPE], GivenShape::List)
    end

    def value(call : Syntax::Value, node : Domain::Node, earlier : Earlier) : JSON::Any?
      hash = Functions.value(call.args.first, node, earlier).try(&.as_h?) || return nil

      JSON::Any.new(hash.keys.map { |key| JSON::Any.new(key) })
    end
  end
end
