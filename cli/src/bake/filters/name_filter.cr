require "./filter"

module Bake::Filters
  struct NameFilter < Filter
    def matches?(node : Domain::Node) : Bool
      node.name_id == id
    end

    def failure(node : Domain::Node) : Miss
      Miss.new.text("expected name to be ").value(to_s).text(" but it is ").value("##{Domain::Naming.kebab(node.name)}")
    end

    def to_s(io : IO) : Nil
      io << '#' << name
    end
  end
end
