struct Ctt::Wording
  PLURAL_MAN_WORDS_TAKING_S = Set{"german", "roman", "shaman", "talisman", "ottoman", "caiman", "cayman"}

  ACRONYM_ENDING        = /[A-Z]{2,}\z/
  ACRONYM_ENDING_PLURAL = /[A-Z]{2,}s\z/

  memoized def plural : String
    return "#{@text}s" if mixed_case? && @text.matches?(ACRONYM_ENDING)
    return @text if mixed_case? && @text.matches?(ACRONYM_ENDING_PLURAL)

    last_word_changed(&.wording.pluralized)
  end

  private def mixed_case? : Bool
    @text != @text.upcase
  end

  memoized protected def pluralized : String
    lowercase = @text.downcase
    plural = PLURAL_MAN_WORDS_TAKING_S.includes?(lowercase) ? "#{lowercase}s" : ruled_plural(lowercase)

    cased_like(@text, plural)
  end
end
