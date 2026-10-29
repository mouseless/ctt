module Bake::Parsing
  class ConfigParser
    def initialize(@parsers : ParserRegistry)
    end

    def parse : Syntax::ConfigBlock
      cursor.advance

      Syntax::ConfigBlock.new(parse_body)
    end

    # A block of settings, `{ ... }`, as every define, config and export has.
    def parse_body : Array(Syntax::Setting)
      open = cursor.expect(TokenKind::LeftBrace, "{")
      settings = [] of Syntax::Setting
      cursor.until_closed(open) { settings << parse_setting }

      settings
    end

    private def parse_setting : Syntax::Setting
      name = cursor.expect_name
      return parse_block(name) if cursor.current.kind.left_brace?

      cursor.expect_assignment
      values = [parse_value]
      while cursor.accept?(TokenKind::Comma)
        values << parse_value
      end

      cursor.end_statement

      Syntax::Setting.new(name.text, name.position, values, [] of Syntax::Setting)
    end

    private def parse_block(name : Token) : Syntax::Setting
      open = cursor.advance
      settings = [] of Syntax::Setting
      cursor.until_closed(open) { settings << parse_setting }

      Syntax::Setting.new(name.text, name.position, [] of Syntax::SettingValue, settings)
    end

    private def parse_value : Syntax::SettingValue
      return text_value if cursor.current.kind.text?

      first = cursor.expect_name
      words = [first.text]
      while cursor.current.kind.name?
        words << cursor.advance.text
      end

      Syntax::SettingValue.new(words.join(' '), first.position)
    end

    private def text_value : Syntax::SettingValue
      token = cursor.advance

      Syntax::SettingValue.new(token.text, token.position)
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
