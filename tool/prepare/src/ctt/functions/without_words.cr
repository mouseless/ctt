module Ctt::Functions
  struct WithoutWords
    def arguments : Range(Int32, Int32)
      2..MANY
    end
  end
end
