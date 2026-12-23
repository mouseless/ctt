module Ctt::Functions
  struct Concat
    def evaluate(call : Declarations::Value, context : Context) : Result
      list = false
      parts = call.args.flat_map do |argument|
        result = argument.evaluate(context)
        return result if result.error

        list ||= result.list?
        texts = argument.texts(call, result.present)
        texts.is_a?(Error) ? return Result.new(error: texts) : texts
      end

      return Result.new(parts.map { |part| Trees::Value.new(part) }) if list

      parts.empty? ? Result.new : Result.new(parts.join)
    end
  end
end
