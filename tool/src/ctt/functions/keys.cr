require "./function"

module Ctt::Functions
  # `keys(attr(texts))`: a hash's keys, in order, as JavaScript's
  # `Object.keys`.
  struct Keys < ValueFunction
    NAME = "keys"

    def calls : Enumerable(String)
      {Attr::NAME}
    end

    def check(call : Syntax::Value, node_type : Domain::NodeType?, schema : Domain::Schema?) : Nil
      call.args.each do |argument|
        raise Diagnostics::NotSupportedError.new(call.position, "#{NAME}()") unless argument.kind.call?

        Functions.check_value(argument, node_type, schema)
      end
    end

    def value(call : Syntax::Value, node : Domain::Node) : JSON::Any?
      hash = Functions.value(call.args.first, node).try(&.as_h?) || return nil

      JSON::Any.new(hash.keys.map { |key| JSON::Any.new(key) })
    end
  end
end
