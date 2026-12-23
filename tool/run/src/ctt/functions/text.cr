module Ctt::Functions
  abstract struct TextFunction
    abstract def converted(text : Ctt::Wording, arguments : Array(String)) : String | Array(String)

    def evaluate(call : Declarations::Value, context : Context) : Result
      given = call.args.first
      result = given.evaluate(context)
      return result if result.error
      return Result.new if result.none?

      arguments = [] of String
      call.args.each(within: 1..) do |argument|
        texts = argument.texts(call, context, several: self.arguments.end == MANY)
        return Result.new(error: texts) if texts.is_a?(Error)

        return Result.new if texts.empty?

        arguments.concat(texts)
      end

      texts = given.texts(call, result)
      return Result.new(error: texts) if texts.is_a?(Error)

      found = texts.flat_map { |text| converted(text.wording, arguments) }
      value = if result.list? || splitting?
                Trees::Value.new(found.map { |text| Trees::Value.new(text) })
              else
                found.first?.try { |text| Trees::Value.new(text) }
              end

      Result.new(value, text: true)
    end
  end
end
