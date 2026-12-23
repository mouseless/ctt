module Ctt::Functions
  struct First
    def pick(items : Array(Trees::Item)) : Trees::Item?
      items.first?
    end
  end
end
