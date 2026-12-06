struct Ctt::Wording
  memoized def singular : String
    return @text.rchop if mixed_case? && @text.matches?(ACRONYM_ENDING_PLURAL)

    last_word_changed(&.wording.singularized)
  end

  memoized protected def singularized : String
    cased_like(@text, ruled_singular(@text.downcase))
  end
end
