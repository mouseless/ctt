require "./simple_selector"

module Bake::Selectors
  struct IdSelector < SimpleSelector
    # A given ID as names match, a generated one by its prefix.
    def matches?(node : Domain::Node) : Bool
      own = node.id
      return own.written?(name) if own.generated?

      node.given_id_key == id
    end

    def failure(node : Domain::Node) : Miss
      own = node.id
      shown = own.generated? ? node.shown_id : Domain::Naming.kebab(own.text)

      Miss.new.text("expected ID to be ").value(to_s).text(" but it is ").value("##{shown}")
    end

    def to_s(io : IO) : Nil
      io << '#' << name
    end
  end
end
