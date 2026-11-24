require "./picking"

module Ctt::Functions
  struct First < PickingFunction
    NAME = "first"

    def pick(items : Array(T)) : T? forall T
      items.first?
    end
  end
end
