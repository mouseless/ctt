require "./token_nonterminals"
require "./registered_parser"

module Ctt::Parsing
  # `@layer`: tiers and levels, each entry placed by its `index`, or last
  # with none.
  class LayerParser
    include RegisteredParser
    include TokenNonterminals

    OFFSET_WORDS = OrderText::ANCHORS.keys
    ORDER_WORDS  = [OrderText::KEYWORD_GLOBAL, OrderText::KEYWORD_DEFAULT, OrderText::KEYWORD_OPTIONAL]

    AXES  = [Transforming::Layers::AXIS_TIER, Transforming::Layers::AXIS_LEVEL]
    INDEX = "index"

    INDEX_FIRST  = "first"
    INDEX_LAST   = "last"
    INDEX_AFTER  = "after"
    INDEX_BEFORE = "before"

    @indexes : Hash(String, Proc(Syntax::LayerIndex))

    def initialize(@parsers : ParserRegistry)
      @indexes = {
        INDEX_FIRST  => -> { Syntax::PlaceIndex.new(1).as(Syntax::LayerIndex) },
        INDEX_LAST   => -> { Syntax::LastIndex.new.as(Syntax::LayerIndex) },
        INDEX_AFTER  => -> { neighbour(INDEX_AFTER) { |name| after(name) } },
        INDEX_BEFORE => -> { neighbour(INDEX_BEFORE) { |name| before(name) } },
      }
    end

    def parse : Array(Syntax::LayerEntry)
      cursor.advance
      open = cursor.expect(TokenKind::LeftBrace)
      recovery.collected(open) { parse_axis }.flatten
    end

    # `<axis> <entries>`: `tier { derived { ... } }`.
    private def parse_axis : Array(Syntax::LayerEntry)
      axis = read_word(AXES)
      open = cursor.expect(TokenKind::LeftBrace)
      recovery.collected(open) { parse_entry(axis.text) }
    end

    # `NAME { <index>? }`
    private def parse_entry(axis : String) : Syntax::LayerEntry
      name = @parsers.token.name
      recovery.keeping do
        raise OffsetWordLayerError.new(name.position, name.text) if OFFSET_WORDS.includes?(name.text)
        raise OrderWordLayerError.new(name.position, name.text) if ORDER_WORDS.includes?(name.text)
      end

      open = cursor.expect(TokenKind::LeftBrace)
      index = Syntax::LastIndex.new.as(Syntax::LayerIndex)
      recovery.statements(open) { index = parse_index }

      Syntax::LayerEntry.new(axis, name.text, name.position, index)
    end

    # `<index>`: `index: first;`, `last`, `after(NAME)`, `before(NAME)` or a
    # number.
    private def parse_index : Syntax::LayerIndex
      read_word([INDEX])
      cursor.expect_assignment
      index = parse_position
      cursor.end_statement

      index
    end

    # `<position>`: a word, or a whole number from 1.
    private def parse_position : Syntax::LayerIndex
      return @indexes[read_word(@indexes.keys, "a number").text].call unless cursor.current.kind.number?

      number = cursor.advance
      place = number.text.to_i? || 0
      raise ExpectedError.new(number.position, "a whole number from 1", cursor.describe(number)) if place < 1

      Syntax::PlaceIndex.new(place).as(Syntax::LayerIndex)
    end

    # `(NAME)`, the entry an index places this one next to.
    private def neighbour(word : String, & : Token -> T) : T forall T
      yield cursor.parenthesized(word) { @parsers.token.name }
    end

    private def after(name : Token) : Syntax::LayerIndex
      Syntax::AfterIndex.new(name.text, name.position).as(Syntax::LayerIndex)
    end

    private def before(name : Token) : Syntax::LayerIndex
      Syntax::BeforeIndex.new(name.text, name.position).as(Syntax::LayerIndex)
    end
  end
end
