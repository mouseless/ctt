struct Ctt::Wording
  def counted(count : Int) : String
    "#{count} #{inflected(count)}"
  end
end
