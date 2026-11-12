require "./filter"

module Bake::Filters
  # `[base.entity]`, `[method#update]`, `[property-type[is-enum]]`: the node
  # a field references, its child node, one item of its list, or the parent,
  # by its kind, filtered like a node, brackets included.
  struct ReferenceFilter < Filter
    # How it's written, so a miss quotes it so: `[a.b]` or `.a(...)`.
    enum Form
      Bracket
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

    # On the one node it reaches, a failing field filter shows the value it
    # tested: `but its child has path="other"`.
    def failure(node : Domain::Node) : Miss
      miss = Miss.new.text("expected ").value(to_s)
      targets = node.related(name)
      return miss.text(" but it has no #{name}") if targets.empty?
      return miss.text(" but no item of its #{name} passes") if targets.size > 1

      target = targets.first
      failed = filters.find { |filter| !filter.matches?(target) }
      return failed.tested(miss, name, target) if failed.is_a?(FieldFilter)

      miss.text(" but its #{name} is ").value(target.label)
    end

    def to_s(io : IO) : Nil
      if form.call?
        io << '.' << name << '('
        filters.each(&.to_s(io))
        io << ')'
      else
        io << '[' << name
        filters.each(&.to_s(io))
        io << ']'
      end
    end
  end
end
