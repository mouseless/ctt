module Ctt::Functions
  abstract struct Conversion
    abstract def converted(item : Trees::Value) : Trees::Value?

    def converted(item : Trees::Value, context : Context) : Trees::Value?
      converted(item)
    end

    def read_as : String?
    end

    def read_as(context : Context) : String?
      read_as
    end

    def evaluate(call : Declarations::Value, context : Context) : Result
      given = call.args.first
      result = given.evaluate(context)
      return result if result.error

      value = Functions.listed_value(result) || return Result.new
      list = value.items
      found = (list || [value]).reject(&.none?).map do |item|
        converted(item, context) || return failed(call, given, item, context)
      end

      list ? Result.new(found) : Result.new(found.first?)
    end

    private def failed(
      call : Declarations::Value,
      given : Declarations::Value,
      item : Trees::Value,
      context : Context,
    ) : Result
      text = item.as_s?
      wanted = read_as(context)
      unless text && wanted
        shown = Attributes::DataType.shown(item)

        error = Attributes::TypeMismatchError.new(given.position, "#{call.text}()", taken.map(&.name), shown)
        return Result.new(error: error)
      end

      Result.new(error: UnreadTextError.new(given.position, "#{call.text}()", wanted, text))
    end
  end
end
