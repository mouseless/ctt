struct Ctt::Wording
  LISTED_CONJUNCTION = "and"

  def self.listed(
    items : Array(String),
    conjunction : String = LISTED_CONJUNCTION,
  ) : String
    return items.first? || "" if items.size < 2

    "#{items[...-1].join(", ")} #{conjunction} #{items.last}"
  end
end
