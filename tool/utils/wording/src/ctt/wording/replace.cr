struct Ctt::Wording
  def replace(match : String, replacement : String) : String
    @text.sub(match, replacement)
  end
end
