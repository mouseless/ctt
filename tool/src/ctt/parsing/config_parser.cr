require "./registered_parser"

module Ctt::Parsing
  class ConfigParser
    include RegisteredParser

    UNBUILT = {"target-id"}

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
      raise Diagnostics::NotSupportedError.new(current.position, current.text) if UNBUILT.includes?(current.text)

      name = @parsers.token.name
      cursor.expect_assignment
      value = parse_value
      cursor.end_statement

      Syntax::Setting.new(name.text, name.position, value)
    end

    private def parse_custom : Syntax::CustomAttribute
      name = cursor.advance
      cursor.expect_assignment
      values = @parsers.declaration.parse_custom_values
      current = cursor.current
      if current.kind.order? && current.text.strip == OrderSyntax::KEYWORD_DEFAULT
        raise Diagnostics::NotSupportedError.new(current.position, "!#{OrderSyntax::KEYWORD_DEFAULT}")
      end

      cursor.end_statement

      Syntax::CustomAttribute.new(name.text, name.position, values)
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
