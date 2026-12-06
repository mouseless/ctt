struct Ctt::Wording
  ARTICLE_VOWEL      = /\A[aeiou]/i
  ARTICLE_Y_SOUND    = /\A(uid?\z|uint|uni(?![nm])|us[aeu]|ut[ei]|ur[ai]|url|ubi|uku|uli|uu|eu|one|once)/i
  ARTICLE_SILENT_H   = /\A(hour|honest|hono|heir)/i
  ARTICLE_AN_LETTERS = "aefhilmnorsx"

  memoized def article : String
    "#{an?(words.first? || @text) ? "an" : "a"} #{@text}"
  end

  private def an?(word : String) : Bool
    return ARTICLE_AN_LETTERS.includes?(word[0].downcase) if word.size > 1 && word == word.upcase || capital?(word)
    return false if word.matches?(ARTICLE_Y_SOUND)

    word.matches?(ARTICLE_SILENT_H) || word.matches?(ARTICLE_VOWEL)
  end

  private def capital?(word : String) : Bool
    word.size == 1 && word[0].uppercase? && words.size > 1
  end
end
