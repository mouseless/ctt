module Ctt::Functions
  struct Last
    def pick(items : Array(Trees::Item)) : Trees::Item?
      items.last?
    end
  end
end
