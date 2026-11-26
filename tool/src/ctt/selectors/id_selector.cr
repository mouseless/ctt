require "./simple_selector"

module Ctt::Selectors
  struct IdSelector < SimpleSelector
    getter? exact : Bool
    getter? prefix : Bool

    def initialize(
      name : String, position : Position,
      @exact : Bool = false,
    )
      super(name, position)
      @prefix = Trees::Id.prefix?(name)
    end

    def matches?(node : Trees::Node) : Bool
      own = node.id
      return own.text == name if exact?
      return own.written?(name) if own.generated?

      node.given_id_key == id
    end

    def key?(key : String) : Bool
      exact? ? key == name : key.naming.id == id
    end

    def failure(node : Trees::Node) : Miss
      own = node.id
      shown = own.generated? ? node.shown_id : own.text.naming.kebab

      Miss.new.text("expected ID to be ").value(to_s).text(" but it is ").value("##{shown}")
    end

    def to_s(io : IO) : Nil
      return io << "#`" << name << '`' if exact?

      io << '#' << name
    end
  end
end
