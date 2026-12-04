module Ctt::Functions
  struct Concat
    def evaluate(call : Declarations::Value, context : Context) : Result
      parts = [] of JSON::Any
      list = false
      call.args.each do |argument|
        result = argument.evaluate(context)
        return result if result.error

        given = Functions.bare_value(result) || next
        items = given.as_a?
        list ||= !items.nil?
        (items || [given]).each do |item|
          next if item.raw.nil?

          parts << (item.as_s? ? item : return Functions.mismatch(call, argument, item))
        end
      end

      Result.new(list ? JSON::Any.new(parts) : JSON::Any.new(parts.join(&.as_s)))
    end
  end
end
