require "./registered_parser"

module Ctt::Parsing
  class ConfigParser
    include RegisteredParser

    def parse : Syntax::ConfigBlock
      cursor.advance
      open = cursor.expect(TokenKind::LeftBrace)
      items = recovery.collected(open) { parse_setting }

      settings = items.compact_map(&.as?(Syntax::Setting))

      Syntax::ConfigBlock.new(settings, items.compact_map(&.as?(Syntax::CustomAttribute)))
    end

    private def parse_setting : Syntax::Setting | Syntax::CustomAttribute
      current = cursor.current
      return parse_custom if current.kind.custom_attribute?

      name = @parsers.token.name
      cursor.expect_assignment
      value = parse_value
      default = read_default
      cursor.end_statement

      Syntax::Setting.new(name.text, name.position, value, default)
    end

    private def parse_custom : Syntax::CustomAttribute
      name = cursor.advance
      cursor.expect_assignment
      values = @parsers.declaration.parse_custom_values
      values.each { |value| refuse_value(value) }
      values.find(&.kind.entry?.!=(values.first.kind.entry?)).try { |mixed| raise MixedConfigValuesError.new(mixed.position) }
      default = read_default
      cursor.end_statement

      Syntax::CustomAttribute.new(name.text, name.position, values, default)
    end

    private def refuse_value(value : Syntax::Value) : Nil
      raise Declarations::UnquotedTextError.new(value.position, value.text) if value.kind.name? && !value.auto?
      return unless value.auto? || (value.kind.call? && value.text != Functions::Var::NAME)

      raise ConfigValueError.new(value.position, value.kind.call? ? "#{value.text}()" : value.text)
    end

    private def read_default : Position?
      default = nil.as(Position?)
      while default_ahead?
        token = cursor.advance
        recovery.keeping { raise DefaultTwiceError.new(token.position) } if default
        default ||= token.position
      end

      default
    end

    private def default_ahead? : Bool
      current = cursor.current

      current.kind.order? && current.text.strip == OrderSyntax::KEYWORD_DEFAULT
    end

    private def parse_value : Syntax::SettingValue
      return literal_value if cursor.current.kind.text? || cursor.current.kind.number?

      word = @parsers.token.name
      if Syntax::Value::BOOLEANS.has_key?(word.keyword)
        return Syntax::SettingValue.new(word.text, word.position, literal: true, given: "a boolean")
      end

      Syntax::SettingValue.new(word.text, word.position)
    end

    private def literal_value : Syntax::SettingValue
      token = cursor.advance
      given = "a number" if token.kind.number?

      Syntax::SettingValue.new(token.text, token.position, literal: true, given: given)
    end
  end
end
