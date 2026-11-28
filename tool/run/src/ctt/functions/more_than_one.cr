module Ctt::Functions
  def self.more_than_one(call : Declarations::Value, result : Result, context : Context) : Error?
    argument = call.args.first
    entries = result.value.try(&.as_h?).try(&.size) || 0
    if entries > 1
      return Attributes::TooManyValuesError.new(argument.position, "#{call.text}()", entries, context.node)
    end
    nodes = result.nodes
    return nil unless nodes.size > 1 && entries == 0

    CrossLinks::TooManyNodesError.new(argument.position, "#{call.text}()", nodes.first.node_type.keyword, nodes)
  end
end
