module Ctt::Functions
  struct Join
    SEPARATOR = ","

    def evaluate(call : Declarations::Value, context : Context) : Result
      given, separator = call.args.first, call.args[1]?
      result = given.evaluate(context)
      return result if result.error || result.none?

      between = separator ? separator.texts(call, context) : [SEPARATOR]
      return Result.new(error: between) if between.is_a?(Error)
      return Result.new if between.empty?

      texts = given.texts(call, result.present)
      texts.is_a?(Error) ? Result.new(error: texts) : Result.new(texts.join(between.first))
    end
  end
end
