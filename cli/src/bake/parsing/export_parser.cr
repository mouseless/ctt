require "./token_nonterminals"

module Bake::Parsing
  # `@export`: a tree's name, then a file kind and its path, or a block of
  # them (`<exports>`); or a block of trees, each with its own. Only the
  # source tree's tree is built; the target tree's export is skipped.
  class ExportParser
    include TokenNonterminals

    def initialize(@parsers : ParserRegistry)
    end

    def parse : Array(Syntax::Export)
      at_rule = cursor.advance
      return parse_tree(at_rule, at_rule.position) unless cursor.current.kind.left_brace?

      open = cursor.advance
      exports = [] of Syntax::Export
      cursor.until_closed(open) { @parsers.recovering { exports.concat(parse_tree(at_rule, cursor.current.position)) } }

      exports
    end

    # `source tree "source.json";`: a tree's name and its exports; a skipped
    # target is warned `at` the at-rule, or in a block at its name.
    private def parse_tree(at_rule : Token, at : Position) : Array(Syntax::Export)
      tree = read_tree_name
      if tree.text == TARGET
        @parsers.skipped(at, "#{at_rule.text} #{TARGET}")
        cursor.skip_statement

        return [] of Syntax::Export
      end

      parse_exports.compact_map do |kind, path|
        next Syntax::Export.new(SOURCE, path) if kind == TREE

        @parsers.keeping do
          raise Diagnostics::NotSupportedError.new(path.position, "#{at_rule.text} #{SOURCE} #{SCHEMA}")
        end
      end
    end

    # `<exports>`: `tree "source.json";`, or a block of `<export-entry>`s.
    private def parse_exports : Array({String, Syntax::SettingValue})
      unless cursor.current.kind.left_brace?
        kind = read_file_kind
        if cursor.current.kind.left_brace?
          open = cursor.advance
          cursor.skip_block(open)
          # A schema's options, or a tree's export rules, skipped whole.
          unbuilt = kind.text == SCHEMA ? SCHEMA : "#{TREE} { ... }"
          @parsers.keeping { raise Diagnostics::NotSupportedError.new(open.position, "@export #{SOURCE} #{unbuilt}") }

          return [] of {String, Syntax::SettingValue}
        end

        path = read_out_path
        @parsers.keeping { cursor.expect(TokenKind::Semicolon, ";") }

        return [{kind.text, path}]
      end

      open = cursor.advance
      entries = [] of {String, Syntax::SettingValue}
      cursor.until_closed(open) { @parsers.recovering { entries << parse_export_entry } }

      entries
    end

    # `<export-entry>`: `tree: "source.json";`
    private def parse_export_entry : {String, Syntax::SettingValue}
      kind = read_file_kind
      cursor.expect_assignment
      path = read_out_path
      cursor.end_statement

      {kind.text, path}
    end

    # `<out-path>`: a path in quotes, a plain one inside out-dir: no `..`,
    # leading `/`, `.` or glob.
    private def read_out_path : Syntax::SettingValue
      path = read_path
      text = path.text
      steps = text.split('/')
      @parsers.keeping do
        raise ExportPathOutsideError.new(path.position, text) if text.starts_with?('/') || steps.includes?("..")
        raise ExportPathDotError.new(path.position, text) if steps.includes?(".")
        raise ExportPathGlobError.new(path.position, text) if Loading::Paths.glob?(text)
      end

      Syntax::SettingValue.new(text, path.position, literal: true)
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
