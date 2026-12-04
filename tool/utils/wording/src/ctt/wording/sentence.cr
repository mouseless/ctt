struct Ctt::Wording
  memoized def sentence : String
    mixed = mixed?

    words.each_with_index.join(' ') do |word, at|
      next capitalized(word, mixed) if at == 0

      run?(word, mixed) ? word : word.downcase
    end
  end
end
