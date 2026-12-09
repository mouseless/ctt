struct Ctt::Wording
  memoized def without_words(words : Array(String)) : String
    taken = words.to_set
    word_spans = spans
    cuts = word_spans.map_with_index do |span, at|
      cut(word_spans, at) if taken.includes?(@text.byte_slice(span.begin, span.size))
    end

    String.build(@text.bytesize) do |io|
      kept = 0
      cuts.compact.each do |cut|
        io.write(@text.to_slice[kept...cut.begin]) if cut.begin > kept
        kept = Math.max(kept, cut.end)
      end
      io.write(@text.to_slice[kept..])
    end
  end

  private def cut(spans : Array(Range(Int32, Int32)), at : Int32) : Range(Int32, Int32)
    span = spans[at]
    following = spans[at + 1]?
    return (span.begin...following.begin) if following
    return (spans[at - 1].end...span.end) if at > 0

    span
  end
end
