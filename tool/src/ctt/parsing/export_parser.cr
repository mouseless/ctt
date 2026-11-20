require "./token_nonterminals"
require "./registered_parser"

module Ctt::Parsing
  # `@export`: a tree's name, then a file kind and its path, or a block of
  # them (`<exports>`); or a block of trees, each with its own. Only the
  # source tree's tree is built; the target tree's export is skipped.
  class ExportParser
    include RegisteredParser
    include TokenNonterminals

    def parse : Array(Syntax::Export)
      @parsers.trees.parse { |at_rule, at| parse_tree(at_rule, at) }
    end

    # `tree "source.json";`, the source tree's exports.
    private def parse_tree(at_rule : Token, at : Position) : Array(Syntax::Export)
      parse_exports(at).compact_map do |kind, path|
        next Syntax::Export.new(SOURCE, path) if kind == TREE

        recovery.keeping do
          raise Diagnostics::NotSupportedError.new(at, "#{at_rule.text} #{SOURCE} #{SCHEMA}")
        end
      end
    end

    # `<exports>`: `tree "source.json";`, or a block of `<export-entry>`s.
    private def parse_exports(start : Position) : Array({String, Syntax::SettingValue})
      unless cursor.current.kind.left_brace?
        return [parse_entry(start) { recovery.keeping { cursor.expect(TokenKind::Semicolon) } }].compact
      end

      recovery.collected(cursor.advance) do
        parse_entry(cursor.current.position, assigned: true) { cursor.end_statement }
      end.compact
    end

    # `<export-entry>`: `tree: "source.json";`, its `:` dropped on one line. A
    # schema's options, or a tree's export rules, are skipped whole, at where
    # the entry starts.
    private def parse_entry(start : Position, assigned : Bool = false, & : -> _) : {String, Syntax::SettingValue}?
      kind = read_file_kind
      if cursor.current.kind.left_brace?
        cursor.skip_block(cursor.advance)
        unbuilt = kind.text == SCHEMA ? SCHEMA : "#{TREE} { ... }"
        recovery.keeping { raise Diagnostics::NotSupportedError.new(start, "@export #{SOURCE} #{unbuilt}") }

        return nil
      end

      cursor.expect_assignment if assigned
      path = read_out_path
      yield

      {kind.text, path}
    end

    # `<out-path>`
    private def read_out_path : Syntax::SettingValue
      path = read_path
      text = path.text
      steps = text.split('/')
      recovery.keeping do
        raise ExportPathOutsideError.new(path.position, text) if text.starts_with?('/') || steps.includes?("..")
        raise ExportPathDotError.new(path.position, text, steps.first == ".") if steps.includes?(".")
        raise ExportPathGlobError.new(path.position, text) if Loading::Paths.glob?(text)
        raise ExportPathFileError.new(path.position, text) if steps.last.empty?
        raise ExportPathEmptyPartError.new(path.position, text) if steps.includes?("")
      end

      Syntax::SettingValue.new(text, path.position, literal: true)
    end
  end
end
