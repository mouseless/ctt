struct Ctt::Wording
  memoized def pascal : String
    mixed = mixed?

    words.join { |word| capitalized(word, mixed) }
  end
end
