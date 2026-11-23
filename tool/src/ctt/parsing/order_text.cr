module Ctt::Parsing
  module OrderText
    KEYWORD_DEFAULT  = "default"
    KEYWORD_GLOBAL   = "global"
    KEYWORD_OPTIONAL = "optional"

    PATTERN_WORD   = /\S+/
    PATTERN_OFFSET = /\A(absolutemin|absolutemax|min|max)?([+-]\d+)?\z/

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

    private def self.offset(word : String, found : Regex::MatchData, global : Bool, position : Position) : Int32
      anchor = found[1]?.try { |name| (global ? GLOBAL_ANCHORS : ANCHORS)[name] } || 0_i64
      value = anchor + (found[2]?.try(&.to_i64) || 0_i64)
      bounds = global ? GLOBAL_OFFSETS : OFFSETS
      raise OrderOutOfBoundsError.new(position, word, global, value > 0) unless bounds.includes?(value)

      value.to_i32
    end
  end
end
