module Ctt::Functions
  abstract struct TextFunction
    abstract def converted(text : Ctt::Wording, arguments : Array(String)) : String | Array(String)

    def evaluate(call : Declarations::Value, context : Context) : Result
      given, *rest = call.args
      result = given.evaluate(context)
      return result if result.error

      first = Functions.listed_value(result) || return Result.new
      arguments = [] of String
      rest.each do |argument|
        other = argument.evaluate(context)
        return other if other.error

        value = Functions.bare_value(other) || return Result.new
        Functions.items(value).each { |item| arguments << (item.as_s? || return Functions.mismatch(call, argument, item)) }
      end

      list = first.as_a? || first.as_h?.try(&.values)
      texts = [] of JSON::Any
      (list || [first]).each do |item|
        next if item.raw.nil?

        text = item.as_s? || return Functions.mismatch(call, given, item)
        found = converted(text.wording, arguments)
        found.is_a?(Array) ? found.each { |part| texts << JSON::Any.new(part) } : texts << JSON::Any.new(found)
      end

      Result.new(list || splitting? ? JSON::Any.new(texts) : texts.first?)
    end
  end
end
