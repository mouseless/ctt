module Ctt::Declarations::Values
  struct Call < Value
    getter function : Functions::Function?

    def initialize(syntax : Syntax::Value)
      super(syntax)
      @function = Functions::FUNCTIONS[syntax.text]?
    end

    def list : Functions::ListFunction?
      function.as?(Functions::ListFunction)
    end

    def reading : Functions::ReadingFunction?
      function.as?(Functions::ReadingFunction)
    end

    def check(checking : Functions::Checking) : Nil
      found = reading || Functions.unbuilt(syntax)
      Functions.check_count(syntax, found)

      found.check(self, checking)
    end

    def given(checking : Functions::Checking) : Functions::Given?
      reading.try(&.given(self, checking))
    end
  end
end
