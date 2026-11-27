module Ctt::Functions
  struct Last
    def pick(items : Array(T)) : T? forall T
      items.last?
    end
  end
end
