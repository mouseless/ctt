require "./simple_selector"

module Ctt::Selectors
  struct IdSelector < SimpleSelector
    getter? exact : Bool
    getter? prefix : Bool

    def initialize(name : String, position : Position, @exact : Bool = false)
      super(name, position)
      @prefix = Domain::Id.prefix?(name)
    end

    def matches?(node : Domain::Node) : Bool
      own = node.id
      return own.text == name if exact?
      return own.written?(name) if own.generated?

      node.given_id_key == id
    end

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
