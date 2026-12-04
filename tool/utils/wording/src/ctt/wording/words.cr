struct Ctt::Wording
  memoized def words : Array(String)
    spans.map { |span| @text.byte_slice(span.begin, span.size) }
  end

  private def last_word_changed(& : String -> String) : String
    span = spans.last?
    return @text unless span

    changed = yield @text.byte_slice(span.begin, span.size)
    "#{@text.byte_slice(0, span.begin)}#{changed}#{@text.byte_slice(span.end, @text.bytesize - span.end)}"
  end

  memoized private def spans : Array(Range(Int32, Int32))
    spans = [] of Range(Int32, Int32)
    start = nil.as(Int32?)
    previous = '\0'
    reader = Char::Reader.new(@text)
    while reader.has_next?
      char = reader.current_char
      at = reader.pos
      if SEPARATORS.includes?(char)
        start.try { |from| spans << (from...at) }
        start = nil
      elsif start.nil?
        start = at
      elsif char.uppercase? && word_starts?(previous, reader.peek_next_char)
        spans << (start...at)
        start = at
      end
      previous = char
      reader.next_char
    end
    start.try { |from| spans << (from...@text.bytesize) }

    spans
  end

  private def word_starts?(previous : Char, following : Char) : Bool
    previous.lowercase? || previous.number? || (previous.uppercase? && following.lowercase?)
  end
end
