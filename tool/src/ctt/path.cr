struct Path
  def shown_from(base : Path) : String
    relative_to(base).to_posix.to_s
  end
end
