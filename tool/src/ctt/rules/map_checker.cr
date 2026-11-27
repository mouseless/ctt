require "../declarations/checker"

module Ctt::Rules
  struct MapChecker < Declarations::Checker
    def check : Nil
      Functions.check(value, Functions::Checking.new(nil, selectors))
    end
  end
end
