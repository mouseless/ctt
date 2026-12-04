struct Ctt::Wording
  memoized def camel : String
    mixed = mixed?

    words.each_with_index.join { |word, at| at == 0 ? word.downcase : capitalized(word, mixed) }
  end
end
