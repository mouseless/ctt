struct Ctt::Wording
  memoized def kebab : String
    words.join('-', &.downcase)
  end
end
