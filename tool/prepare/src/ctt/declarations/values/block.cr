module Ctt::Declarations::Values
  struct Block < Value
    def check(checking : Functions::Checking) : Nil
    end

    def given(checking : Functions::Checking) : Functions::Given?
    end
  end
end
