module Ctt::Diagnostics
  class SheetError
    def with_hint(hint : NextStep) : SheetError
      SheetError.new(position, diagnostic.problem, hint, diagnostic.code)
    end
  end
end
