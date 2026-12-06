module Ctt::Functions
  struct Key
    def evaluate(call : Declarations::Value, context : Context) : Result
      result = call.args.first.evaluate(context)
      return result if result.error

      result.entry.try { |entry| return entry[1].raw.nil? ? Result.new : Result.new(JSON::Any.new(entry[0])) }
      Functions.more_than_one(call, result, context).try { |error| return Result.new(error: error) }
      if given = Functions.bare_value(result)
        return Result.new(error: KeyOfError.new(call.args.first.position, Attributes::DataType.shown(given)))
      end
      return Result.new unless result.nodes.size == 1

      Result.new(result.nodes.first.id_value)
    end
  end
end
