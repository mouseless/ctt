struct Ctt::Wording
  PLURAL_MAN_WORDS_TAKING_S = Set{"german", "roman", "shaman", "talisman", "ottoman", "caiman", "cayman"}

  memoized def plural : String
    last_word_changed(&.wording.pluralized)
  end

  memoized protected def pluralized : String
    lowercase = @text.downcase
    plural = PLURAL_MAN_WORDS_TAKING_S.includes?(lowercase) ? "#{lowercase}s" : ruled_plural(lowercase)

    cased_like(@text, plural)
  end
end
