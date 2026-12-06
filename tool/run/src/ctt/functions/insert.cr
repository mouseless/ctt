module Ctt::Functions
  struct Insert
    def evaluate(call : Declarations::Value, context : Context) : Result
      given, position, item = call.args
      result = given.evaluate(context)
      return result if result.error

      added = item.evaluate(context)
      return added if added.error

      list = Functions.bare_value(result).try { |value| Functions.items(value) } || [] of JSON::Any
      value = added.value || return Result.new(JSON::Any.new(list))
      moved = value.as_s? || value.to_json
      at = place(position, list.size, context, moved, listed: true) do |neighbour|
        found = neighbour.evaluate(context)
        found.error || list.index(found.value)
      end
      return Result.new(error: at) if at.is_a?(Error)

      Result.new(JSON::Any.new(list[0, at] + Functions.items(value) + list[at..]))
    end
  end
end
