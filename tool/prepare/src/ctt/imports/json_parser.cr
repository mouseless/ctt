module Ctt::Imports
  class JsonParser < JSON::Parser
    def read : Trees::Value
      value = value()
      check :EOF

      value
    end

    private def value : Trees::Value
      case token.kind
      when .begin_array?  then list
      when .begin_object? then object
      when .int?          then taken(token.int_value)
      when .float?        then taken(token.float_value)
      when .string?       then taken(token.string_value)
      when .true?         then taken(true)
      when .false?        then taken(false)
      when .null?         then taken(Trees::None.new)
      else                     unexpected_token
      end
    end

    private def taken(raw : Trees::Value::Type) : Trees::Value
      next_token

      Trees::Value.new(raw)
    end

    private def list : Trees::Value
      held = [] of Trees::Value
      next_token
      nest do
        until token.kind.end_array?
          held << value
          next if token.kind.end_array?

          check :COMMA
          next_token
          unexpected_token if token.kind.end_array?
        end
      end

      taken(held)
    end

    private def object : Trees::Value
      held = {} of String => Trees::Value
      next_token_expect_object_key
      nest do
        until token.kind.end_object?
          check :STRING
          key = token.string_value
          next_token
          check :COLON
          next_token
          held[key] = value
          next if token.kind.end_object?

          check :COMMA
          next_token_expect_object_key
          unexpected_token if token.kind.end_object?
        end
      end

      taken(held)
    end
  end
end
