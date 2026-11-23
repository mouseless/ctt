module Ctt::Parsing
  # An order's text, `theme override max-5`, the one token `!` starts, split
  # into its tier, level and offset words.
  module OrderText
    # Words an order takes besides tiers and levels, and the markers going
    # before it.
    KEYWORD_DEFAULT  = "default"
    KEYWORD_GLOBAL   = "global"
    KEYWORD_OPTIONAL = "optional"

    PATTERN_WORD   = /\S+/
    PATTERN_OFFSET = /\A(absolutemin|absolutemax|min|max)?([+-]\d+)?\z/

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

    # `<order>`, `theme override max-5`, its text after `!`; `start` is where
    # the text begins.
    def self.parse(text : String, start : Position) : Syntax::OrderSpec?
      words = [] of Syntax::OrderWord
      offset = nil.as(Int32?)
      global = false
      text.scan(PATTERN_WORD) do |match|
        word = match[0]
        position = start.copy_with(column: start.column + match.begin)
        raise OffsetLastError.new(position) if offset

        found = word.match(PATTERN_OFFSET)
        if word == KEYWORD_GLOBAL && words.empty? && !global
          global = true
        elsif found && (found[1]? || found[2]?)
          offset = offset(word, found, global, position)
        else
          raise GlobalOrderNameError.new(position) if global
          raise OrderNamesError.new(position) if words.size == 2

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
  end
end
