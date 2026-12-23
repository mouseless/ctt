module Ctt::Functions
  abstract struct Conversion
    abstract def converted(item : Trees::Value, context : Context) : Trees::Value?

    def read_as : String?
    end

    def read_as(context : Context) : String?
      read_as
    end

    def evaluate(call : Declarations::Value, context : Context) : Result
      given = call.args.first
      result = given.evaluate(context)
      return result if result.error || result.none?

      found = result.present.map do |item|
        read = item.as?(Trees::Entry).try { |entry| converted(entry.value, context) }
        read || return failed(call, given, item, context)
      end

      result.list? ? Result.new(found) : Result.new(found.first?)
    end

    private def failed(
      call : Declarations::Value,
      given : Declarations::Value,
      item : Trees::Item,
      context : Context,
    ) : Result
      text = item.text
      wanted = read_as(context)
      unless text && wanted
        error = Attributes::TypeMismatchError.new(given.position, "#{call.text}()", taken.map(&.name), item.shown_type)

        return Result.new(error: error)
      end

      Result.new(error: UnreadTextError.new(given.position, "#{call.text}()", wanted, text))
    end
  end
end
