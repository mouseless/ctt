module Bake::Parsing
  # `@config`'s body: settings (`name: value;`), nested entries
  # (`name { ... }`) and bare entries (`name;`, `name?;`).
  class ConfigParser
    # Settings not built yet: the attribute naming the target tree's IDs.
    UNBUILT = {"target-id"}

    def initialize(@parsers : ParserRegistry)
    end

    def parse : Syntax::ConfigBlock
      cursor.advance

      Syntax::ConfigBlock.new(parse_body)
    end

    def parse_body : Array(Syntax::Setting)
      open = cursor.expect(TokenKind::LeftBrace, "{")
      settings = [] of Syntax::Setting
      cursor.until_closed(open) { @parsers.recovering { settings << parse_setting } }

      settings
    end

    private def parse_setting : Syntax::Setting
      current = cursor.current
      if current.kind.custom_property? || UNBUILT.includes?(current.text)
        raise Diagnostics::NotSupportedError.new(current.position, current.text)
      end

      name = cursor.expect_name
      return parse_block(name) if cursor.current.kind.left_brace?
      return parse_bare(name) unless cursor.current.kind.colon?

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
      cursor.until_closed(open) { @parsers.recovering { settings << parse_setting } }

      Syntax::Setting.new(name.text, name.position, [] of Syntax::SettingValue, settings)
    end

    private def parse_bare(name : Token) : Syntax::Setting
      optional = cursor.accept?(TokenKind::Question)
      cursor.end_statement

      Syntax::Setting.new(name.text, name.position, [] of Syntax::SettingValue, [] of Syntax::Setting, optional)
    end

    # A value is a string or words (`theme base`, one value in two parts),
    # with a trailing '?' for optional; commas separate a list's values.
    private def parse_value : Syntax::SettingValue
      return literal_value if cursor.current.kind.text? || cursor.current.kind.number?

      first = cursor.expect_name
      words = [first.text]
      while cursor.current.kind.name?
        words << cursor.advance.text
      end

      optional = cursor.accept?(TokenKind::Question)

      Syntax::SettingValue.new(words.join(' '), first.position, optional)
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
