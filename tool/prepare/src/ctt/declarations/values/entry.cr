module Ctt::Declarations::Values
  class Entry < Value
    def check(checking : Functions::Checking) : Nil
    end

    def given(checking : Functions::Checking) : Functions::Given?
    end
  end
end
