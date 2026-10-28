module Bake
  class ConfigParser
    def initialize(@parsers : ParserRegistry)
    end

    def parse : ConfigBlock
      cursor.advance
      open = cursor.expect(TokenKind::LeftBrace, "{")
      settings = [] of Setting
      cursor.until_closed(open) { settings << parse_setting }

      ConfigBlock.new(settings)
    end

    private def parse_setting : Setting
      name = cursor.expect_name
      cursor.expect_assignment
      values = [parse_value]
      while cursor.accept?(TokenKind::Comma)
        values << parse_value
      end
      cursor.end_statement

      Setting.new(name.text, name.position, values)
    end

    private def parse_value : SettingValue
      return text_value if cursor.current.kind.text?
      first = cursor.expect_name
      words = [first.text]
      while cursor.current.kind.name?
        words << cursor.advance.text
      end

      SettingValue.new(words.join(' '), first.position)
    end

    private def text_value : SettingValue
      token = cursor.advance

      SettingValue.new(token.text, token.position)
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
