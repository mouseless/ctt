struct Ctt::Wording
  def split(separator : String) : Array(String)
    @text.split(separator)
  end
end
