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
      parse_exports(at, tree).compact_map do |kind, path|
        next Syntax::Export.new(tree, path) if kind.tree?

        recovery.keeping do
          raise Diagnostics::NotSupportedError.new(at, "#{at_rule.text} #{tree_text(tree)} #{FILE_SCHEMA}")
        end
      end
    end

    private def tree_text(tree : Syntax::TreeName) : String
      tree.target? ? TREE_TARGET : TREE_SOURCE
    end

    private def parse_exports(
      start : Position,
      tree : Syntax::TreeName,
    ) : Array({Syntax::FileKind, Syntax::SettingValue})
      unless cursor.current.kind.left_brace?
        return [parse_entry(start, tree) { recovery.keeping { cursor.expect(TokenKind::Semicolon) } }].compact
      end

      recovery.collected(cursor.advance) do
        parse_entry(cursor.current.position, tree, assigned: true) { cursor.end_statement }
      end.compact
    end

    private def parse_entry(
      start : Position,
      tree : Syntax::TreeName,
      assigned : Bool = false,
      & : -> _
    ) : {Syntax::FileKind, Syntax::SettingValue}?
      kind = read_file_kind
      if cursor.current.kind.left_brace?
        cursor.skip_block(cursor.advance)
        unbuilt = kind.text == FILE_SCHEMA ? FILE_SCHEMA : "#{FILE_TREE} { ... }"
        recovery.keeping { raise Diagnostics::NotSupportedError.new(start, "@export #{tree_text(tree)} #{unbuilt}") }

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
      parts = text.split('/')
      recovery.keeping do
        raise ExportPathOutsideError.new(path.position, text) if text.starts_with?('/') || parts.includes?("..")
        raise ExportPathDotError.new(path.position, text, parts.first == ".") if parts.includes?(".")
        raise ExportPathGlobError.new(path.position, text) if Sheets::SheetPath.glob?(text)
        raise ExportPathFileError.new(path.position, text) if parts.last.empty?
        raise ExportPathEmptyPartError.new(path.position, text) if parts.includes?("")
      end

      Syntax::SettingValue.new(text, path.position, literal: true)
    end
  end
end
