module Ctt::Sheets
  struct SheetPath
    ANY  = "*"
    DEEP = "**"

    def self.glob?(text : String) : Bool
      text.includes?(ANY)
    end
  end
end
