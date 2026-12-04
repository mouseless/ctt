struct Ctt::Wording
  private def capitalized(word : String, mixed : Bool) : String
    run?(word, mixed) ? word : word.capitalize
  end

  private def run?(word : String, mixed : Bool) : Bool
    mixed && word.count(&.letter?) > 1 && word == word.upcase
  end

  private def mixed? : Bool
    @text.each_char.any?(&.lowercase?)
  end

  private def cased_like(word : String, lowercase : String) : String
    return lowercase.upcase if word.count(&.letter?) > 1 && word == word.upcase
    return lowercase.sub(0, lowercase[0].upcase) if word[0].uppercase?

    lowercase
  end
end
