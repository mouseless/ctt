module Ctt::Selectors
  struct ComputedIdSelector
    @context : Box(Functions::Context)? = nil

    protected setter context : Box(Functions::Context)?

    def bound(context : Functions::Context) : SimpleSelector
      copy = dup
      copy.context = Box.new(context)

      copy
    end

    def at(node : Trees::Node) : SimpleSelector
      context = @context.try(&.object) || return self
      name = Declarations::Value.of(value).evaluate(context.testing(node)).value.try(&.as_s?) || return self

      IdSelector.new(name, position, exact: true)
    end

    def matches?(node : Trees::Node) : Bool
      false
    end

    def failure(node : Trees::Node) : Miss
      Miss.new.text(expected_opening).value(to_s).text(" but it gives no ID")
    end
  end
end
