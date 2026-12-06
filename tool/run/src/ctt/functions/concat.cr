module Ctt::Functions
  struct Concat
    def evaluate(call : Declarations::Value, context : Context) : Result
      parts = [] of JSON::Any
      list = false
      found = false
      call.args.each do |argument|
        result = argument.evaluate(context)
        return result if result.error

        list ||= result.nodes.empty? && result.value.try(&.as_a?).try(&.empty?) || false
        given = Functions.bare_value(result) || next
        found = true
        items = given.as_a? || given.as_h?.try(&.values)
        list ||= !items.nil?
        (items || [given]).each do |item|
          next if item.raw.nil?

          parts << (item.as_s? ? item : return Functions.mismatch(call, argument, item))
        end
      end

      return Result.new(JSON::Any.new(parts)) if list
      return Result.new unless found

      Result.new(JSON::Any.new(parts.join(&.as_s)))
    end
  end
end
