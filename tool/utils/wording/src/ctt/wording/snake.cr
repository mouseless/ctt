struct Ctt::Wording
  memoized def snake : String
    words.join('_', &.downcase)
  end
end
