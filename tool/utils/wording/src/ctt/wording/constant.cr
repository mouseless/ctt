struct Ctt::Wording
  memoized def constant : String
    words.join('_', &.upcase)
  end
end
