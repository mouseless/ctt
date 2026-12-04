struct Ctt::Wording
  memoized def singular : String
    last_word_changed(&.wording.singularized)
  end

  memoized protected def singularized : String
    cased_like(@text, ruled_singular(@text.downcase))
  end
end
