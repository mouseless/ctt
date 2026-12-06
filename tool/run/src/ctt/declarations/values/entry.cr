module Ctt::Declarations::Values
  struct Entry
    def evaluate(context : Functions::Context) : Functions::Result
      key = Functions.key(args.first, context)
      return Functions::Result.new(error: key) if key.is_a?(Error)

      result = args.last.evaluate(context)
      return result if result.error

      value = result.value || return Functions::Result.new(entry: {key, JSON::Any.new(nil)})

      Functions::Result.new(value, entry: {key, value})
    end
  end
end
