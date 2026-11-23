require "./registered_parser"

module Ctt::Parsing
  class ConfigParser
    include RegisteredParser

    UNBUILT = {"target-id"}

    def parse : Syntax::ConfigBlock
      cursor.advance
      open = cursor.expect(TokenKind::LeftBrace)
      Syntax::ConfigBlock.new(recovery.collected(open) { parse_setting })
    end

    private def parse_setting : Syntax::Setting
      current = cursor.current
      if current.kind.custom_property? || UNBUILT.includes?(current.text)
        raise Diagnostics::NotSupportedError.new(current.position, current.text)
      end

      name = @parsers.token.name
      cursor.expect_assignment
      value = parse_value
      cursor.end_statement

      Syntax::Setting.new(name.text, name.position, value)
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
