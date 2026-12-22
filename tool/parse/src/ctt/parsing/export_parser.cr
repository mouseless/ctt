require "./token_nonterminals"
require "./registered_parser"

module Ctt::Parsing
  class ExportParser
    include RegisteredParser
    include TokenNonterminals

    def parse : Array(Syntax::Export | Syntax::ExportRules)
      @parsers.trees.parse { |at_rule, at, tree| parse_tree(at_rule, at, tree) }
    end

    private def parse_tree(
      at_rule : Token,
      at : Position,
      tree : Syntax::TreeName,
    ) : Array(Syntax::Export | Syntax::ExportRules)
      parse_exports(at, tree).compact_map do |kind, start, given|
        next exported(tree, start, given) if kind.tree?

        recovery.keeping do
          raise Diagnostics::NotSupportedError.new(at, "#{at_rule.text} #{tree_text(tree)} #{FILE_SCHEMA}")
        end
      end
    end

    private def exported(tree : Syntax::TreeName, start : Position, path : Syntax::SettingValue) : Syntax::Export
      Syntax::Export.new(tree, path)
    end

    private def exported(tree : Syntax::TreeName, start : Position, rules : Array(Syntax::Rule)) : Syntax::ExportRules
      Syntax::ExportRules.new(tree, start, rules)
    end

    private def tree_text(tree : Syntax::TreeName) : String
      tree.target? ? TREE_TARGET : TREE_SOURCE
    end

    private def parse_exports(
      start : Position,
      tree : Syntax::TreeName,
    ) : Array({Syntax::FileKind, Position, Syntax::SettingValue | Array(Syntax::Rule)})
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
    ) : {Syntax::FileKind, Position, Syntax::SettingValue | Array(Syntax::Rule)}?
      kind = Syntax::FileKind.parse(read_file_kind.text)
      if cursor.current.kind.left_brace?
        return {kind, start, @parsers.tree_rules.parse} if kind.tree?

        cursor.skip_block(cursor.advance)
        unbuilt = "#{SheetParser::AT_RULE_EXPORT} #{tree_text(tree)} #{FILE_SCHEMA}"
        recovery.keeping { raise Diagnostics::NotSupportedError.new(start, unbuilt) }

        return nil
      end

      cursor.expect_assignment if assigned
      path = read_out_path
      yield

      {kind, start, path}
    end

    private def read_out_path : Syntax::SettingValue
      path = read_path
      OutPath.problem(path.text, path.position).try { |problem| recovery.keeping { raise problem } }

      Syntax::SettingValue.new(path.text, path.position, literal: true)
    end
  end
end
