require "./simple_selector"

module Ctt::Selectors
  struct IdSelector < SimpleSelector
    # `exact`: written in backticks, so it matches only the ID's whole text.
    getter? exact : Bool
    # Whether the name could be a generated ID's prefix, which no index of
    # given IDs holds; worked out once, as each rule looks it up.
    getter? prefix : Bool

    def initialize(name : String, position : Position, @exact : Bool = false)
      super(name, position)
      @prefix = Domain::Id.prefix?(name)
    end

    # A given ID as names match, a generated one by its prefix; in
    # backticks, either only as the tree writes it, whole.
    def matches?(node : Domain::Node) : Bool
      own = node.id
      return own.text == name if exact?
      return own.written?(name) if own.generated?

      node.given_id_key == id
    end

    # A hash's key, as a given ID matches: as names match, or in backticks
    # whole.
    def key?(key : String) : Bool
      exact? ? key == name : Domain::Names.id(key) == id
    end

    def failure(node : Domain::Node) : Miss
      own = node.id
      shown = own.generated? ? node.shown_id : Domain::Naming.kebab(own.text)

      Miss.new.text("expected ID to be ").value(to_s).text(" but it is ").value("##{shown}")
    end

    def to_s(io : IO) : Nil
      return io << "#`" << name << '`' if exact?

      io << '#' << name
    end
  end
end
