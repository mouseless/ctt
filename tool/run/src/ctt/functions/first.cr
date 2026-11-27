module Ctt::Functions
  struct First
    def pick(items : Array(T)) : T? forall T
      items.first?
    end
  end
end
