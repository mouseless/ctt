struct Ctt::Wording
  private def capitalized(word : String, mixed : Bool) : String
    run?(word, mixed) ? word : word.capitalize
  end

  private def run?(word : String, mixed : Bool) : Bool
    stem = word.ends_with?('s') ? word.rchop : word

    mixed && stem.count(&.letter?) > 1 && stem == stem.upcase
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
