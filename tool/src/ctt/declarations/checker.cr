module Ctt::Declarations
  abstract struct Checker
    getter rule : Syntax::Rule
    getter declaration : Syntax::Declaration
    getter selectors : Selectors::SelectorChecker
    getter values : Array(Value)

    def initialize(@rule : Syntax::Rule, @declaration : Syntax::Declaration, @selectors : Selectors::SelectorChecker)
      @values = @declaration.values.map { |value| Value.new(value) }
    end

    def value : Value
      values.first
    end
  end
end
