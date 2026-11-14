require "./token_nonterminals"

module Ctt::Parsing
  # `@layer`: tiers and levels, each entry placed by its `index`, or last
  # with none. A name orders use can't name an entry.
  class LayerParser
    include TokenNonterminals

    # The words an order's offset uses, then the ones an order uses.
    OFFSET_WORDS = ANCHORS.keys
    ORDER_WORDS  = [ORDER_GLOBAL, ORDER_DEFAULT]

    AXES  = [Transforming::Layers::AXIS_TIER, Transforming::Layers::AXIS_LEVEL]
    INDEX = "index"

    INDEX_FIRST  = "first"
    INDEX_LAST   = "last"
    INDEX_AFTER  = "after"
    INDEX_BEFORE = "before"

    # Each index word, by what reads the rest of it.
    @indexes : Hash(String, Proc(Syntax::LayerIndex))

    def initialize(@parsers : ParserRegistry)
      @indexes = {
        INDEX_FIRST  => -> { Syntax::FirstIndex.new.as(Syntax::LayerIndex) },
        INDEX_LAST   => -> { Syntax::LastIndex.new.as(Syntax::LayerIndex) },
        INDEX_AFTER  => -> { neighbour { |name| after(name) } },
        INDEX_BEFORE => -> { neighbour { |name| before(name) } },
      }
    end

    def parse : Array(Syntax::LayerEntry)
      cursor.advance
      open = cursor.expect(TokenKind::LeftBrace, "{")
      entries = [] of Syntax::LayerEntry
      cursor.until_closed(open) { @parsers.recovering { entries.concat(parse_axis) } }

      entries
    end

    # `<axis> <entries>`: `tier { theme { ... } }`.
    private def parse_axis : Array(Syntax::LayerEntry)
      axis = read_word(AXES)
      open = cursor.expect(TokenKind::LeftBrace, "{")
      entries = [] of Syntax::LayerEntry
      cursor.until_closed(open) { @parsers.recovering { entries << parse_entry(axis.text) } }

      entries
    end

    # `NAME { <index>? }`; with no index, the entry goes last.
    private def parse_entry(axis : String) : Syntax::LayerEntry
      name = cursor.expect_name
      @parsers.keeping do
        raise OffsetWordLayerError.new(name.position, name.text) if OFFSET_WORDS.includes?(name.text)
        raise OrderWordLayerError.new(name.position, name.text) if ORDER_WORDS.includes?(name.text)
      end
      open = cursor.expect(TokenKind::LeftBrace, "{")
      index = Syntax::LastIndex.new.as(Syntax::LayerIndex)
      cursor.until_closed(open) { @parsers.recovering { index = parse_index } }

      Syntax::LayerEntry.new(axis, name.text, name.position, index)
    end

    # `<index>`: `index: first;`, `last`, `after(NAME)` or `before(NAME)`.
    private def parse_index : Syntax::LayerIndex
      read_word([INDEX])
      cursor.expect_assignment
      word = read_word(@indexes.keys)
      index = @indexes[word.text].call
      cursor.end_statement

      index
    end

    # `(NAME)`, the entry an index places this one next to.
    private def neighbour(& : Token -> T) : T forall T
      cursor.expect(TokenKind::LeftParen, "(")
      name = cursor.expect_name
      cursor.expect(TokenKind::RightParen, ")")

      yield name
    end

    private def after(name : Token) : Syntax::LayerIndex
      Syntax::AfterIndex.new(name.text, name.position).as(Syntax::LayerIndex)
    end

    private def before(name : Token) : Syntax::LayerIndex
      Syntax::BeforeIndex.new(name.text, name.position).as(Syntax::LayerIndex)
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
