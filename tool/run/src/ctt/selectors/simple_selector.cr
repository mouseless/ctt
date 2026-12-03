module Ctt::Selectors
  abstract struct SimpleSelector
    abstract def matches?(node : Trees::Node) : Bool
    abstract def failure(node : Trees::Node) : Miss

    def bound(context : Functions::Context) : SimpleSelector
      self
    end

    def at(node : Trees::Node) : SimpleSelector
      self
    end

    def sourceless : Miss
      Miss.new.text(expected_opening).value(to_s).text(" but it has no source")
    end

    private def expected_opening : String
      "expected "
    end
  end
end
