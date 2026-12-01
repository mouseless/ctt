module Ctt::Selectors
  struct IdSelector
    def matches?(node : Trees::Node) : Bool
      own = node.id
      return own.text == name if exact?
      return own.written?(name) if own.generated?

      node.given_id_key == id
    end

    def failure(node : Trees::Node) : Miss
      own = node.id
      shown = own.generated? ? "##{node.shown_id}" : IdSelector.text(exact? ? own.text : own.text.naming.kebab, exact?)

      Miss.new.text("expected ID to be ").value(to_s).text(" but it is ").value(shown)
    end

    def entry_failure(key : String) : Miss
      Miss.new.text(expected_opening).value(to_s).text(" but its entry is ").value(IdSelector.text(key, exact?))
    end

    def key?(key : String) : Bool
      exact? ? key == name : key.naming.id == id
    end

    private def expected_opening : String
      "expected ID to be "
    end
  end
end
