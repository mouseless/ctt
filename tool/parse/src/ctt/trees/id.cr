module Ctt::Trees
  struct Id
    GENERATED_PREFIX  = "x"
    GENERATED_DIGITS  = 16
    GENERATED_SHOWN   =  6
    GENERATED_PATTERN = Regex.new("\\A#{GENERATED_PREFIX}[0-9a-f]{#{GENERATED_SHOWN},#{GENERATED_DIGITS}}\\z")

    def self.prefix?(name : String) : Bool
      name.matches?(GENERATED_PATTERN)
    end
  end
end
