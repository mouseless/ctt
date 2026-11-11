require "./filter"

module Bake::Filters
  # `[base.entity]`, `[method#update]`, `[property-type[is-enum]]`: the node
  # a field references, its child node, one item of its list, or the nearest
  # owner of that kind, filtered like a node, brackets included.
  struct ReferenceFilter < Filter
    # How it's written, so a miss quotes it so: `[a[b]]`, `[a.b]` or
    # `.a(...)`.
    enum Form
      Bracket
      Dotted
      Call
    end

    getter filters : Array(Filter)
    getter form : Form

    def initialize(name : String, position : Position, @filters : Array(Filter), @form : Form = Form::Bracket)
      super(name, position)
    end

    def matches?(node : Domain::Node) : Bool
      node.related(name).any? { |target| filters.all?(&.matches?(target)) }
    end

    def failure(node : Domain::Node) : Miss
      miss = Miss.new.text("expected ").value(to_s)
      targets = node.related(name)
      return miss.text(" but it has no #{name}") if targets.empty?
      return miss.text(" but its #{name} is ").value(targets.first.label) if targets.size == 1

      miss.text(" but no item of its #{name} passes")
    end

    def to_s(io : IO) : Nil
      if form.call?
        io << '.' << name << '('
        filters.each(&.to_s(io))
        io << ')'
      else
        io << '['
        to_s_dotted(io)
        io << ']'
      end
    end

    def to_s_dotted(io : IO) : Nil
      return to_s(io) if form.call?

      io << name
      return filters.each(&.to_s(io)) if form.bracket?

      io << '.'
      filters.first.to_s_dotted(io)
    end
  end
end
