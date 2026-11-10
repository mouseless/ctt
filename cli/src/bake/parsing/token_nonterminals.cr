module Bake::Parsing
  # The small nonterminals, tokens only, that several parsers read: `<path>`,
  # `<tree-name>` and `<file-kind>`. A parser including it has a `cursor`.
  module TokenNonterminals
    SOURCE     = "source"
    TARGET     = "target"
    TREE_NAMES = [SOURCE, TARGET]

    SCHEMA     = "schema"
    TREE       = "tree"
    FILE_KINDS = [SCHEMA, TREE]

    # `"./base"`: a path, in quotes.
    private def read_path : Token
      raise ExpectedError.new(cursor.current.position, "a path in quotes", cursor.describe(cursor.current)) unless cursor.current.kind.text?

      cursor.advance
    end

    # `source` or `target`.
    private def read_tree_name : Token
      read_word(TREE_NAMES)
    end

    # `schema` or `tree`.
    private def read_file_kind : Token
      read_word(FILE_KINDS)
    end

    private def read_word(words : Array(String)) : Token
      word = cursor.expect_name
      raise ExpectedError.new(word.position, words.map { |text| "'#{text}'" }.join(" or "), "'#{word.text}'") unless words.includes?(word.text)

      word
    end
  end
end
