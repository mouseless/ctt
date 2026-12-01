module Ctt::Sheets
  struct SheetPath
    ANY = "*"

    def self.glob?(text : String) : Bool
      text.includes?(ANY)
    end
  end
end
