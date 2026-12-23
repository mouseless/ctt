require "./list_items"

module Ctt::Functions
  struct Distinct
    include ListItems

    def arguments : Range(Int32, Int32)
      1..1
    end
  end
end
