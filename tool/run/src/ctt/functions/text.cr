module Ctt::Functions
  abstract struct TextFunction
    abstract def converted(text : Ctt::Wording, arguments : Array(String)) : String | Array(String)

    def evaluate(call : Declarations::Value, context : Context) : Result
      given, *rest = call.args
      result = given.evaluate(context)
      return result if result.error
      return Result.new if result.none?

      arguments = rest.flat_map do |argument|
        texts = argument.texts(call, context, several: self.arguments.end == MANY)
        return Result.new(error: texts) if texts.is_a?(Error)

        texts.empty? ? return Result.new : texts
      end

      texts = given.texts(call, result.present)
      return Result.new(error: texts) if texts.is_a?(Error)

      found = texts.flat_map { |text| converted(text.wording, arguments) }.map { |text| Trees::Value.new(text) }

      Result.new(result.list? || splitting? ? Trees::Value.new(found) : found.first?, text: true)
    end
  end
end
