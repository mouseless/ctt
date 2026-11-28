module Ctt::Selectors
  abstract struct SimpleSelector
    abstract def matches?(node : Trees::Node) : Bool
    abstract def failure(node : Trees::Node) : Miss

    def sourceless : Miss
      Miss.new.text(expected_opening).value(to_s).text(" but it has no source")
    end

    private def expected_opening : String
      "expected "
    end
  end
end
