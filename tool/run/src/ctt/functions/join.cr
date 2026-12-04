module Ctt::Functions
  struct Join
    SEPARATOR = ","

    def evaluate(call : Declarations::Value, context : Context) : Result
      given, separator = call.args.first, call.args[1]?
      result = given.evaluate(context)
      return result if result.error

      value = Functions.bare_value(result) || return Result.new
      between = SEPARATOR
      if separator
        written = separator.evaluate(context)
        return written if written.error

        found = Functions.bare_value(written) || return Result.new
        between = found.as_s? || return Functions.mismatch(call, separator, found)
      end

      texts = (value.as_a? || [value]).reject(&.raw.nil?).map { |item| item.as_s? || return Functions.mismatch(call, given, item) }

      Result.new(JSON::Any.new(texts.join(between)))
    end
  end
end
