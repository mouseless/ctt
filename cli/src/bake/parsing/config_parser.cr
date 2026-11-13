module Bake::Parsing
  # `@config`'s body: settings, `name: "value";`, each taking a string.
  class ConfigParser
    # Settings not built yet: the attribute naming the target tree's IDs.
    UNBUILT = {"target-id"}

    def initialize(@parsers : ParserRegistry)
    end

    def parse : Syntax::ConfigBlock
      cursor.advance
      open = cursor.expect(TokenKind::LeftBrace, "{")
      settings = [] of Syntax::Setting
      cursor.until_closed(open) { @parsers.recovering { settings << parse_setting } }

      Syntax::ConfigBlock.new(settings)
    end

    private def parse_setting : Syntax::Setting
      current = cursor.current
      if current.kind.custom_property? || UNBUILT.includes?(current.text)
        raise Diagnostics::NotSupportedError.new(current.position, current.text)
      end

      name = cursor.expect_name
      cursor.expect_assignment
      value = parse_value
      cursor.end_statement

      Syntax::Setting.new(name.text, name.position, value)
    end

    # A string, or a number or a word, which loading refuses as a
    # setting's value.
    private def parse_value : Syntax::SettingValue
      return literal_value if cursor.current.kind.text? || cursor.current.kind.number?

      word = cursor.expect_name

      Syntax::SettingValue.new(word.text, word.position)
    end

    private def literal_value : Syntax::SettingValue
      token = cursor.advance

      Syntax::SettingValue.new(token.text, token.position, literal: true, number: token.kind.number?)
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
