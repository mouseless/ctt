struct Ctt::Wording
  ARTICLE_VOWEL      = /\A[aeiou]/i
  ARTICLE_Y_SOUND    = /\A(uni(?![nm])|use|usu|uti|uri|url|eu|one|once)/i
  ARTICLE_SILENT_H   = /\A(hour|honest|hono|heir)/i
  ARTICLE_AN_LETTERS = "aefhilmnorsx"

  memoized def article : String
    "#{an?(words.first? || @text) ? "an" : "a"} #{@text}"
  end

  private def an?(word : String) : Bool
    return ARTICLE_AN_LETTERS.includes?(word[0].downcase) if word.count(&.letter?) > 1 && word == word.upcase
    return false if word.matches?(ARTICLE_Y_SOUND)

    word.matches?(ARTICLE_SILENT_H) || word.matches?(ARTICLE_VOWEL)
  end
end
