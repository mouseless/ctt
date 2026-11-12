module Bake::Parsing
  # The small nonterminals, tokens only, that several parsers read: `<path>`,
  # `<tree-name>`, `<file-kind>` and `<suffix>`, an order with `!default`. A
  # parser including it has a `cursor`.
  module TokenNonterminals
    SOURCE     = "source"
    TARGET     = "target"
    TREE_NAMES = [SOURCE, TARGET]

    SCHEMA     = "schema"
    TREE       = "tree"
    FILE_KINDS = [SCHEMA, TREE]

    ORDER_DEFAULT = "default"
    ORDER_GLOBAL  = "global"
    ORDER_WORD    = /\S+/
    ORDER_OFFSET  = /\A(absolutemin|absolutemax|min|max)?([+-]\d+)?\z/

    # A level's offsets, its anchors 10 inside its bounds; a global order's
    # are a whole run's.
    OFFSETS        = -5000_i64..5000_i64
    GLOBAL_OFFSETS = Int32::MIN.to_i64..Int32::MAX.to_i64
    ANCHORS        = {
      "absolutemin" => OFFSETS.begin,
      "min"         => OFFSETS.begin + 10,
      "max"         => OFFSETS.end - 10,
      "absolutemax" => OFFSETS.end,
    }
    GLOBAL_ANCHORS = {
      "absolutemin" => GLOBAL_OFFSETS.begin,
      "min"         => GLOBAL_OFFSETS.begin + 10,
      "max"         => GLOBAL_OFFSETS.end - 10,
      "absolutemax" => GLOBAL_OFFSETS.end,
    }

    # `"./base"`: a path, in quotes.
    private def read_path : Token
      unless cursor.current.kind.text?
        raise ExpectedError.new(cursor.current.position, "a path in quotes", cursor.describe(cursor.current))
      end

      cursor.advance
    end

    # `<item>`: quoted text, a number or a name; `true`, `false`, `none` and
    # `empty` read as their own kinds.
    private def read_item : Syntax::Value
      token = cursor.current
      kind = case token.kind
             when .text?   then Syntax::ValueKind::Text
             when .number? then Syntax::ValueKind::Number
             when .name?   then ValueParser::LITERALS[token.text]? || Syntax::ValueKind::Name
             else               raise ExpectedError.new(token.position, "a value", cursor.describe(token))
             end
      cursor.advance

      Syntax::Value.new(kind, token.text, token.position)
    end

    # `source` or `target`.
    private def read_tree_name : Token
      read_word(TREE_NAMES)
    end

    # `schema` or `tree`.
    private def read_file_kind : Token
      read_word(FILE_KINDS)
    end

    # `<suffix>`: `!default`, then an order, each optional.
    private def read_suffix : {Syntax::OrderSpec?, Bool}
      order = nil.as(Syntax::OrderSpec?)
      default = false
      while cursor.current.kind.order?
        token = cursor.advance
        if token.text.strip == ORDER_DEFAULT
          raise DefaultAfterOrderError.new(token.position) if order

          default = true
        else
          raise SecondOrderError.new(token.position) if order

          order = TokenNonterminals.order(token.text, token.position.copy_with(column: token.position.column + 1))
          raise MissingOrderError.new(token.position) unless order
        end
      end

      {order, default}
    end

    # `<order>`, `theme override max-5`, its text after `!`; `start` is where
    # the text begins.
    def self.order(text : String, start : Position) : Syntax::OrderSpec?
      words = [] of Syntax::OrderWord
      offset = nil.as(Int32?)
      global = false
      text.scan(ORDER_WORD) do |match|
        word = match[0]
        position = start.copy_with(column: start.column + match.begin)
        raise OffsetLastError.new(position) if offset

        found = word.match(ORDER_OFFSET)
        if word == ORDER_GLOBAL && words.empty? && !global
          global = true
        elsif found && (found[1]? || found[2]?)
          offset = offset(word, found, global, position)
        else
          words << Syntax::OrderWord.new(word, position)
        end
      end

      return nil if words.empty? && !global && offset.nil?

      Syntax::OrderSpec.new(global, words, offset, start)
    end

    # `max-5`: an anchor and a shift, inside a level's offsets, or a run's
    # for a global order.
    private def self.offset(word : String, found : Regex::MatchData, global : Bool, position : Position) : Int32
      anchor = found[1]?.try { |name| (global ? GLOBAL_ANCHORS : ANCHORS)[name] } || 0_i64
      value = anchor + (found[2]?.try(&.to_i64) || 0_i64)
      raise OrderOutOfBoundsError.new(position, word) unless (global ? GLOBAL_OFFSETS : OFFSETS).includes?(value)

      value.to_i32
    end

    private def read_word(words : Array(String)) : Token
      word = cursor.expect_name
      unless words.includes?(word.text)
        quoted = words.map { |text| "'#{text}'" }
        listed = quoted.size > 1 ? "#{quoted[...-1].join(", ")} or #{quoted.last}" : quoted.first
        raise ExpectedError.new(word.position, listed, "'#{word.text}'")
      end

      word
    end
  end
end
