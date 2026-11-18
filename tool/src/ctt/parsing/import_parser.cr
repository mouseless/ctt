require "./token_nonterminals"

module Ctt::Parsing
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

    # `source schema "./source.schema.json";`: a tree's name and its imports;
    # a skipped target is warned `at` the at-rule, or in a block at its name.
    private def parse_tree(at_rule : Token, at : Position) : Array(Syntax::Source)
      tree = read_tree_name
      if tree.text == TARGET
        @parsers.skipped(at, "#{at_rule.text} #{TARGET}")
        cursor.skip_statement

        return [] of Syntax::Source
      end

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
        placement = parse_file_end(kind) { @parsers.keeping { cursor.expect(TokenKind::Semicolon, ";") } }

        return [{kind.text, files, placement}]
      end

      open = cursor.advance
      imports = [] of {String, Array(Syntax::SettingValue), Syntax::Placement?}
      cursor.until_closed(open) do
        @parsers.recovering do
          kind = read_file_kind
          cursor.expect_assignment
          files = parse_files
          placement = parse_file_end(kind) { cursor.end_statement }
          imports << {kind.text, files, placement}
        end
      end

      imports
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
      places = [] of Syntax::Place
      cursor.until_closed(open) { @parsers.recovering { places << parse_place } }

      Syntax::Placement.new(places)
    end

    # `NAME: <placed>`: `content();`, or a block, either after `match(n)`.
    private def parse_place : Syntax::Place
      name = cursor.expect_name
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
      cursor.expect(TokenKind::LeftParen, "(")
      index = cursor.current
      raise ExpectedError.new(index.position, "a number", cursor.describe(index)) unless index.kind.number?

      cursor.advance
      cursor.expect(TokenKind::RightParen, ")")

      Syntax::Match.new(index.text.to_i, word.position)
    end

    # `content()`, the one value a placement takes but a block.
    private def expect_content : Nil
      unless call_named?(CONTENT)
        current = cursor.current
        found = current.kind.text? ? "'#{current.text.inspect}'" : cursor.describe(current)
        raise ExpectedError.new(current.position, PLACED, found)
      end

      cursor.advance
      cursor.expect(TokenKind::LeftParen, "(")
      cursor.expect(TokenKind::RightParen, ")")
    end

    private def call_named?(name : String) : Bool
      cursor.current.kind.name? && cursor.current.text == name && cursor.peek.kind.left_paren?
    end

    MATCH   = "match"
    CONTENT = "content"
    PLACED  = "'content()' or 'match()'"

    # `<files>`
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
