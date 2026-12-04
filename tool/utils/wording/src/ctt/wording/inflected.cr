struct Ctt::Wording
  def inflected(count : Int) : String
    count == 1 ? @text : plural
  end
end
