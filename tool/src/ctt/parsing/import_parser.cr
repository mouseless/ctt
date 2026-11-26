require "./token_nonterminals"
require "./registered_parser"

module Ctt::Parsing
  class ImportParser
    include RegisteredParser
    include TokenNonterminals

    MATCH   = "match"
    CONTENT = "content"
    PLACED  = "'content()' or 'match()'"

    def parse : Array(Syntax::TreeInput)
      @parsers.trees.parse { |at_rule, _, tree| parse_tree(at_rule, tree) }
    end

    private def parse_tree(at_rule : Token, tree : Syntax::TreeName) : Array(Syntax::TreeInput)
      parse_imports.flat_map do |kind, files, placement|
        files.map do |path|
          Syntax::TreeInput.new(tree, Syntax::FileKind.parse(kind), at_rule.position, path, nil, placement: placement)
        end
      end
    end

    private def parse_imports : Array({String, Array(Syntax::SettingValue), Syntax::Placement?})
      unless cursor.current.kind.left_brace?
        kind = read_file_kind
        files = parse_files
        placement = parse_file_end(kind) { recovery.keeping { cursor.expect(TokenKind::Semicolon) } }

        return [{kind.text, files, placement}]
      end

      recovery.collected(cursor.advance) do
        kind = read_file_kind
        cursor.expect_assignment
        files = parse_files
        placement = parse_file_end(kind) { cursor.end_statement }

        {kind.text, files, placement}
      end
    end

    private def parse_file_end(kind : Token, & : -> _) : Syntax::Placement?
      if cursor.current.kind.left_brace?
        return parse_placement if kind.text == FILE_TREE

        raise SchemaPlacementError.new(cursor.current.position)
      end

      yield

      nil
    end

    private def parse_placement : Syntax::Placement
      open = cursor.advance
      Syntax::Placement.new(recovery.collected(open) { parse_place })
    end

    private def parse_place : Syntax::Place
      name = @parsers.token.attribute_name(@parsers.token.name)
      cursor.expect_assignment
      match = parse_match if call_named?(MATCH)
      return Syntax::Place.new(name.text, name.position, match, parse_placement) if cursor.current.kind.left_brace?

      expect_content
      cursor.end_statement

      Syntax::Place.new(name.text, name.position, match)
    end

    private def parse_match : Syntax::Match
      word = cursor.advance
      index = cursor.parenthesized(word.text) { @parsers.token.number }

      Syntax::Match.new(index.text, index.text.to_i? || 0, word.position)
    end

    private def expect_content : Nil
      unless call_named?(CONTENT)
        current = cursor.current

        raise ExpectedError.new(current.position, PLACED, cursor.describe(current))
      end

      cursor.advance
      cursor.parenthesized(CONTENT) { }
    end

    private def call_named?(name : String) : Bool
      cursor.word?(name) && cursor.peek.kind.left_paren?
    end

    private def parse_files : Array(Syntax::SettingValue)
      cursor.separated { read_file }
    end

    private def read_file : Syntax::SettingValue
      path = read_path

      Syntax::SettingValue.new(path.text, path.position, literal: true)
    end
  end
end
