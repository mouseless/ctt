require "./token_nonterminals"

module Bake::Parsing
  # `@import`: a tree's name, then a file kind and its path, or a block of
  # them (`<imports>`). The target tree's is skipped, as it isn't built yet.
  class ImportParser
    include TokenNonterminals

    def initialize(@parsers : ParserRegistry)
    end

    def parse : Array(Syntax::Source)
      at_rule = cursor.advance
      tree = read_tree_name
      if tree.text == TARGET
        @parsers.skipped(at_rule.position, "#{at_rule.text} #{TARGET}")
        cursor.skip_statement

        return [] of Syntax::Source
      end

      parse_imports.map { |kind, path| Syntax::Source.new(kind, at_rule.position, path, nil) }
    end

    # `<imports>`: `schema "./source.schema.json";`, or a block of
    # `schema: "./source.schema.json";`.
    private def parse_imports : Array({String, Syntax::SettingValue})
      unless cursor.current.kind.left_brace?
        kind = read_file_kind
        files = parse_files
        @parsers.keeping { cursor.expect(TokenKind::Semicolon, ";") }

        return [{kind.text, files}]
      end

      open = cursor.advance
      imports = [] of {String, Syntax::SettingValue}
      cursor.until_closed(open) do
        @parsers.recovering do
          kind = read_file_kind
          cursor.expect_assignment
          files = parse_files
          cursor.end_statement
          imports << {kind.text, files}
        end
      end

      imports
    end

    # `<files>`: a path; a list of them isn't built yet.
    private def parse_files : Syntax::SettingValue
      path = read_path

      Syntax::SettingValue.new(path.text, path.position, literal: true)
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
