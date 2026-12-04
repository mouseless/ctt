struct Ctt::Wording
  TITLE_SMALL_WORDS = %w(a an the and as but if nor or so yet at by for in of off on to up via)

  memoized def title : String
    mixed = mixed?

    words.each_with_index.join(' ') do |word, at|
      small = word.downcase
      at > 0 && TITLE_SMALL_WORDS.includes?(small) ? small : capitalized(word, mixed)
    end
  end
end
