require "./token_nonterminals"
require "./registered_parser"

module Ctt::Parsing
  # `@import`: a tree's name, then a file kind and its paths, or a block of
  # them (`<imports>`); or a block of trees, each with its own. The target
  # tree's is skipped, as it isn't built yet.
  class ImportParser
    include RegisteredParser
    include TokenNonterminals

    def parse : Array(Syntax::Source)
      @parsers.trees.parse { |at_rule, _| parse_tree(at_rule) }
    end

    # `schema "./source.schema.json";`, the source tree's imports.
    private def parse_tree(at_rule : Token) : Array(Syntax::Source)
      parse_imports.flat_map do |kind, files, placement|
        files.map { |path| Syntax::Source.new(kind, at_rule.position, path, nil, placement: placement) }
      end
    end

    # `<imports>`: `schema "./source.schema.json";`, or a block of
    # `schema: "./source.schema.json";`.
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

    # `<file-end>`: `;`, or after a tree's files, a placement.
    private def parse_file_end(kind : Token, & : -> _) : Syntax::Placement?
      return parse_placement if kind.text == TREE && cursor.current.kind.left_brace?

      yield

      nil
    end

    # `<placement>`: `{ locales: match(1) { texts: content(); } }`.
    private def parse_placement : Syntax::Placement
      open = cursor.advance
      Syntax::Placement.new(recovery.collected(open) { parse_place })
    end

    # `NAME: <placed>`: `content();`, or a block, either after `match(n)`.
    private def parse_place : Syntax::Place
      name = @parsers.token.name
      cursor.expect_assignment
      match = parse_match if call_named?(MATCH)
      return Syntax::Place.new(name.text, name.position, match, parse_placement) if cursor.current.kind.left_brace?

      expect_content
      cursor.end_statement

      Syntax::Place.new(name.text, name.position, match)
    end

    # `<match>`: `match(1)`.
    private def parse_match : Syntax::Match
      word = cursor.advance
      index = cursor.parenthesized(word.text) { @parsers.token.number }

      Syntax::Match.new(index.text, index.text.to_i? || 0, word.position)
    end

    # `content()`, the one value a placement takes but a block.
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

    MATCH   = "match"
    CONTENT = "content"
    PLACED  = "'content()' or 'match()'"

    # `<files>`
    private def parse_files : Array(Syntax::SettingValue)
      cursor.separated { read_file }
    end

    private def read_file : Syntax::SettingValue
      path = read_path

      Syntax::SettingValue.new(path.text, path.position, literal: true)
    end
  end
end
