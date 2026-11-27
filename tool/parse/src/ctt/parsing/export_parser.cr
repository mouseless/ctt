require "./token_nonterminals"
require "./registered_parser"

module Ctt::Parsing
  class ExportParser
    include RegisteredParser
    include TokenNonterminals

    def parse : Array(Syntax::Export)
      @parsers.trees.parse { |at_rule, at, tree| parse_tree(at_rule, at, tree) }
    end

    private def parse_tree(at_rule : Token, at : Position, tree : Syntax::TreeName) : Array(Syntax::Export)
      if tree.target?
        recovery.skipped(at, "#{at_rule.text} #{TREE_TARGET}")
        cursor.skip_statement

        return [] of Syntax::Export
      end

      parse_exports(at).compact_map do |kind, path|
        next Syntax::Export.new(tree, path) if kind.tree?

        recovery.keeping do
          raise Diagnostics::NotSupportedError.new(at, "#{at_rule.text} #{TREE_SOURCE} #{FILE_SCHEMA}")
        end
      end
    end

    private def parse_exports(start : Position) : Array({Syntax::FileKind, Syntax::SettingValue})
      unless cursor.current.kind.left_brace?
        return [parse_entry(start) { recovery.keeping { cursor.expect(TokenKind::Semicolon) } }].compact
      end

      recovery.collected(cursor.advance) do
        parse_entry(cursor.current.position, assigned: true) { cursor.end_statement }
      end.compact
    end

    private def parse_entry(
      start : Position,
      assigned : Bool = false,
      & : -> _
    ) : {Syntax::FileKind, Syntax::SettingValue}?
      kind = read_file_kind
      if cursor.current.kind.left_brace?
        cursor.skip_block(cursor.advance)
        unbuilt = kind.text == FILE_SCHEMA ? FILE_SCHEMA : "#{FILE_TREE} { ... }"
        recovery.keeping { raise Diagnostics::NotSupportedError.new(start, "@export #{TREE_SOURCE} #{unbuilt}") }

        return nil
      end

      cursor.expect_assignment if assigned
      path = read_out_path
      yield

      {Syntax::FileKind.parse(kind.text), path}
    end

    private def read_out_path : Syntax::SettingValue
      path = read_path
      text = path.text
      steps = text.split('/')
      recovery.keeping do
        raise ExportPathOutsideError.new(path.position, text) if text.starts_with?('/') || steps.includes?("..")
        raise ExportPathDotError.new(path.position, text, steps.first == ".") if steps.includes?(".")
        raise ExportPathGlobError.new(path.position, text) if Sheets::SheetPath.glob?(text)
        raise ExportPathFileError.new(path.position, text) if steps.last.empty?
        raise ExportPathEmptyPartError.new(path.position, text) if steps.includes?("")
      end

      Syntax::SettingValue.new(text, path.position, literal: true)
    end
  end
end
