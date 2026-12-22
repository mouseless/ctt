require "./token_nonterminals"
require "./registered_parser"

module Ctt::Parsing
  class ExportParser
    include RegisteredParser
    include TokenNonterminals

    def parse : Array(Syntax::ExportItem)
      @parsers.trees.parse { |_, at, tree| parse_exports(at, tree) }
    end

    private def parse_exports(start : Position, tree : Syntax::TreeName) : Array(Syntax::ExportItem)
      unless cursor.current.kind.left_brace?
        return [parse_entry(start, tree) { recovery.keeping { cursor.expect(TokenKind::Semicolon) } }]
      end

      recovery.collected(cursor.advance) do
        parse_entry(cursor.current.position, tree, assigned: true) { cursor.end_statement }
      end
    end

    private def parse_entry(
      start : Position,
      tree : Syntax::TreeName,
      assigned : Bool = false,
      & : -> _
    ) : Syntax::ExportItem
      kind = Syntax::FileKind.parse(read_file_kind.text)
      return kind.tree? ? tree_rules(tree, start) : options(tree, start) if cursor.current.kind.left_brace?

      cursor.expect_assignment if assigned
      path = read_out_path
      yield

      kind.tree? ? Syntax::Export.new(tree, path) : Syntax::ExportSchema.new(tree, start, path)
    end

    private def tree_rules(tree : Syntax::TreeName, start : Position) : Syntax::ExportRules
      Syntax::ExportRules.new(tree, start, @parsers.tree_rules.parse)
    end

    private def options(tree : Syntax::TreeName, start : Position) : Syntax::ExportSchema
      Syntax::ExportSchema.new(tree, start, nil, @parsers.options.parse)
    end

    private def read_out_path : Syntax::SettingValue
      path = read_path

      Syntax::SettingValue.new(path.text, path.position, literal: true)
    end
  end
end
