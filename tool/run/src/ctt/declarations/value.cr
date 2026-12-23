module Ctt::Declarations
  abstract class Value
    def evaluate(context : Functions::Context) : Functions::Result
      Functions::Result.new(syntax.to_value)
    end

    def item(call : Value, context : Functions::Context) : Trees::Item | Error | Nil
      result = evaluate(context)
      result.error.try { |error| return error }

      taken = items(call, result, context)
      taken.is_a?(Error) ? taken : taken.first?
    end

    def texts(call : Value, context : Functions::Context, several : Bool = false) : Array(String) | Error
      result = evaluate(context)
      result.error.try { |error| return error }
      unless several || result.lone_text
        taken = items(call, result, context)
        return taken if taken.is_a?(Error)
      end

      texts(call, result)
    end

    def texts(call : Value, result : Functions::Result) : Array(String) | Error
      result.lone_text.try { |text| return [text] }

      result.present.map { |item| item.text || return misfit(call, item) }
    end

    private def items(
      call : Value, result : Functions::Result, context : Functions::Context,
    ) : Array(Trees::Item) | Error
      taken = result.present
      return taken if taken.size <= 1

      Attributes::TooManyValuesError.new(position, "#{call.text}()", taken.size, context.node)
    end

    private def misfit(call : Value, item : Trees::Item) : Error
      type = item.as?(Trees::Entry).try { |entry| Attributes::DataType.of(entry.value) }
      tip = type.try { |found| Functions.tip(self, found, Functions::TextFunction::TEXT) }
      wanted = [Schemas::Schema::TYPE_STRING]

      Attributes::TypeMismatchError.new(position, "#{call.text}()", wanted, item.shown_type, tip)
    end

    def key_in(context : Functions::Context) : String | Error
      result = evaluate(context)
      result.error.try { |error| return error }

      given = result.nodes.first? || result.value
      return given.as?(Trees::Value).try(&.as_s?) || key_error(given) if given

      Functions::NoKeyError.new(position, to_s, context.node, args.first?.try(&.text))
    end

    def keys_in(context : Functions::Context, & : -> Error?) : Array(String) | Error
      result = evaluate(context)
      result.error.try { |error| return error }
      yield.try { |error| return error } if result.value.try(&.json?)
      result.value.try { |given| return key_error(given) if given.as_h? }

      result.present.map { |item| item.text || return key_error(item.given) }
    end

    private def key_error(given : Trees::Value | Trees::Node) : Error
      shown = case raw = given.is_a?(Trees::Value) ? given.raw : given
              when Trees::Node    then raw.shown
              when Int64, Float64 then "the number #{raw}"
              when Bool           then "the boolean #{raw}"
              when Array          then "a list"
              else                     "a hash"
              end

      Functions::KeyTypeError.new(position, to_s, shown)
    end

    def given_by(
      declaration : Attributes::ValueDeclaration,
      node : Trees::Node,
      attribute : Attributes::Attribute,
      state : Transforming::RunState,
    ) : Trees::Value?
      declaration.written(node, attribute, state)
    end
  end
end
