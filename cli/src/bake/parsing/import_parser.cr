require "./token_nonterminals"

module Bake::Parsing
  # `@import`: a tree's name, then a file kind and its paths, or a block of
  # them (`<imports>`); or a block of trees, each with its own. The target
  # tree's is skipped, as it isn't built yet.
  class ImportParser
    include TokenNonterminals

    def initialize(@parsers : ParserRegistry)
    end

    def parse : Array(Syntax::Source)
      at_rule = cursor.advance
      return parse_tree(at_rule, at_rule.position) unless cursor.current.kind.left_brace?

      open = cursor.advance
      sources = [] of Syntax::Source
      cursor.until_closed(open) { @parsers.recovering { sources.concat(parse_tree(at_rule, cursor.current.position)) } }

      sources
    end

    # `source schema "./source.schema.json";`: a tree's name and its
    # imports, each file a source of its own, in the order written; a
    # skipped target is warned `at` the at-rule, or in a block at its name.
    private def parse_tree(at_rule : Token, at : Position) : Array(Syntax::Source)
      tree = read_tree_name
      if tree.text == TARGET
        @parsers.skipped(at, "#{at_rule.text} #{TARGET}")
        cursor.skip_statement

        return [] of Syntax::Source
      end

      parse_imports.flat_map do |kind, files|
        files.map { |path| Syntax::Source.new(kind, at_rule.position, path, nil) }
      end
    end

    # `<imports>`: `schema "./source.schema.json";`, or a block of
    # `schema: "./source.schema.json";`.
    private def parse_imports : Array({String, Array(Syntax::SettingValue)})
      unless cursor.current.kind.left_brace?
        kind = read_file_kind
        files = parse_files
        @parsers.keeping { cursor.expect(TokenKind::Semicolon, ";") }

        return [{kind.text, files}]
      end

      open = cursor.advance
      imports = [] of {String, Array(Syntax::SettingValue)}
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

    # `<files>`: paths, comma-separated.
    private def parse_files : Array(Syntax::SettingValue)
      files = [read_file]
      while cursor.accept?(TokenKind::Comma)
        files << read_file
      end

      files
    end

    private def read_file : Syntax::SettingValue
      path = read_path

      Syntax::SettingValue.new(path.text, path.position, literal: true)
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
