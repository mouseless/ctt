require "./picking"

module Ctt::Functions
  struct Last < PickingFunction
    NAME = "last"

    def pick(items : Array(T)) : T? forall T
      items.last?
    end
  end
end
