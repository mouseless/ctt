module Ctt::Functions
  struct With
    def evaluate(call : Declarations::Value, context : Context) : Result
      given, position, item = call.args
      result, added = {given, item}.map do |argument|
        found = argument.evaluate(context)
        return found if found.error

        found.node_error(argument.position, call).try { |error| return Result.new(error: error) }
        found
      end

      list = result.listed
      value = added.value || return Result.list(list)
      at = place(position, list.size, context, value.as_s? || value.to_json, listed: true) do |neighbour|
        named(list, neighbour, context)
      end
      return Result.new(error: at) if at.is_a?(Error)

      Result.list(list[0, at] + added.listed + list[at..])
    end
  end
end
