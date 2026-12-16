module Ctt::Attributes
  abstract struct CollectionShape
    def holds_one? : Bool
      false
    end

    def map_auto(& : -> Nil) : Nil
    end
  end

  struct PlusShape
    def holds_one? : Bool
      true
    end

    def map_auto(& : -> Nil) : Nil
      yield
    end
  end
end
