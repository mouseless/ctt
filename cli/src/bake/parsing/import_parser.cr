module Bake::Parsing
  # `@import` and `@export`, which mirror each other: a tree's name, then a
  # file kind and its path, or a block of them. The target tree's are
  # skipped, as it isn't built yet.
  class ImportParser
    SOURCE     = "source"
    TARGET     = "target"
    TREES      = [SOURCE, TARGET]
    SCHEMA     = "schema"
    TREE       = "tree"
    FILE_KINDS = [SCHEMA, TREE]

    def initialize(@parsers : ParserRegistry)
    end

    def parse_import : Array(Syntax::Source)
      at_rule = cursor.current

      parse.map { |kind, path| Syntax::Source.new(kind, at_rule.position, path, nil) }
    end

    def parse_export : Array(Syntax::Export)
      parse.compact_map do |kind, path|
        next Syntax::Export.new(SOURCE, path) if kind == TREE

        @parsers.keeping { raise Diagnostics::NotSupportedError.new(path.position, "#{SheetParser::EXPORT} #{SOURCE} #{SCHEMA}") }
      end
    end

    # Each file kind and its path, none for the target tree.
    private def parse : Array({String, Syntax::SettingValue})
      at_rule = cursor.advance
      tree = cursor.expect_name
      raise ExpectedError.new(tree.position, TREES.map { |name| "'#{name}'" }.join(" or "), "'#{tree.text}'") unless TREES.includes?(tree.text)

      if tree.text == TARGET
        @parsers.skipped(at_rule.position, "#{at_rule.text} #{TARGET}")
        skip

        return [] of {String, Syntax::SettingValue}
      end

      return [file] unless cursor.current.kind.left_brace?

      @parsers.configs.parse_body.compact_map do |setting|
        kind = Syntax::SettingValue.new(setting.name, setting.position)
        path = setting.values.first?
        next unless file_kind?(kind) && path && path.literal

        {setting.name, path}
      end
    end

    # `schema "./source.schema.json";`
    private def file : {String, Syntax::SettingValue}
      kind = cursor.expect_name
      raise ExpectedError.new(kind.position, FILE_KINDS.map { |name| "'#{name}'" }.join(" or "), "'#{kind.text}'") unless FILE_KINDS.includes?(kind.text)
      raise ExpectedError.new(cursor.current.position, "a path in quotes", cursor.describe(cursor.current)) unless cursor.current.kind.text?

      path = cursor.advance
      @parsers.keeping { cursor.expect(TokenKind::Semicolon, ";") }

      {kind.text, Syntax::SettingValue.new(path.text, path.position, literal: true)}
    end

    private def file_kind?(kind : Syntax::SettingValue) : Bool
      return true if FILE_KINDS.includes?(kind.text)

      @parsers.keeping { raise ExpectedError.new(kind.position, FILE_KINDS.map { |name| "'#{name}'" }.join(" or "), "'#{kind.text}'") }

      false
    end

    # The rest of a statement or block, read but not kept.
    private def skip : Nil
      if cursor.current.kind.left_brace?
        cursor.skip_block(cursor.advance)
      else
        until cursor.at_end? || cursor.current.kind.semicolon?
          cursor.advance
        end

        cursor.expect(TokenKind::Semicolon, ";")
      end
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
