struct Ctt::Wording
  def replace_all(match : String, replacement : String) : String
    @text.gsub(match, replacement)
  end
end
