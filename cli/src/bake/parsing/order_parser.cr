module Bake::Parsing
  class OrderParser
    DEFAULT        = "default"
    GLOBAL         = "global"
    WORD           = /\S+/
    POSITION       = /\A(absolutemin|absolutemax|min|max)?([+-]\d+)?\z/
    SLOT           = -5000_i64..4999_i64
    WHOLE          = Int32::MIN.to_i64..Int32::MAX.to_i64
    ANCHORS        = {"absolutemin" => SLOT.begin, "min" => SLOT.begin + 10, "max" => SLOT.end - 10, "absolutemax" => SLOT.end}
    GLOBAL_ANCHORS = {"absolutemin" => WHOLE.begin, "min" => WHOLE.begin + 10, "max" => WHOLE.end - 10, "absolutemax" => WHOLE.end}

    def initialize(@parsers : ParserRegistry)
    end

    # An order and `!default`, in either order, each optional.
    def parse : {Syntax::OrderSpec?, Bool}
      order = nil.as(Syntax::OrderSpec?)
      default = false
      while cursor.current.kind.order?
        token = cursor.advance
        if token.text.strip == DEFAULT
          default = true
        else
          cursor.fail(token, "one order is enough; this is the second") if order

          order = OrderParser.spec(token.text, token.position.copy_with(column: token.position.column + 1))
          cursor.fail(token, "expected an order after '!'") unless order
        end
      end

      {order, default}
    end

    # Reads `theme override max-5`; `start` is where the text begins.
    def self.spec(text : String, start : Position) : Syntax::OrderSpec?
      words = [] of Syntax::OrderWord
      offset = nil.as(Int32?)
      global = false
      text.scan(WORD) do |match|
        word = match[0]
        position = start.copy_with(column: start.column + match.begin)
        raise Diagnostics::SheetError.new(position, "a position ends an order") if offset

        found = word.match(POSITION)
        if word == GLOBAL && words.empty? && !global
          global = true
        elsif found && (found[1]? || found[2]?)
          offset = offset_of(word, found, global, position)
        else
          words << Syntax::OrderWord.new(word, position)
        end
      end

      return nil if words.empty? && !global && offset.nil?

      Syntax::OrderSpec.new(global, words, offset, start)
    end

    private def self.offset_of(word : String, found : Regex::MatchData, global : Bool, position : Position) : Int32
      anchor = found[1]?.try { |name| (global ? GLOBAL_ANCHORS : ANCHORS)[name] } || 0_i64
      value = anchor + (found[2]?.try(&.to_i64) || 0_i64)
      raise Diagnostics::SheetError.new(position, "'#{word}' is past the slot's bounds") unless (global ? WHOLE : SLOT).includes?(value)

      value.to_i32
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
