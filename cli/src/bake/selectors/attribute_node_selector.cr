require "./simple_selector"

module Bake::Selectors
  # `[base.entity]`, `[method#update]`, `[property-type[is-enum]]`: the node
  # a field references, its child node, one item of its list, or the parent,
  # by its kind, filtered like a node, brackets included.
  struct AttributeNodeSelector < SimpleSelector
    # How it's written, so a miss quotes it so: `[a.b]` or `.a(...)`.
    enum Form
      Bracket
      Call
    end

    getter filters : Array(SimpleSelector)
    getter form : Form

    def initialize(name : String, position : Position, @filters : Array(SimpleSelector), @form : Form = Form::Bracket)
      super(name, position)
    end

    def matches?(node : Domain::Node) : Bool
      node.related(name).any? { |target| filters.all?(&.matches?(target)) }
    end

    # On the one node it reaches, a failing field, mark or nested filter
    # shows what it tested: `but its child has path="other"`, `but its
    # target has no marks`, `but its child's leaf has path="other"`.
    def failure(node : Domain::Node) : Miss
      explain(Miss.new.text("expected ").value(to_s), nil, node)
    end

    # The same on the node an owner's attribute `held` reaches, `child` or
    # `child's leaf`.
    def tested(miss : Miss, held : String, node : Domain::Node) : Miss
      explain(miss, held, node)
    end

    private def explain(miss : Miss, held : String?, node : Domain::Node) : Miss
      path = held ? "#{held}'s #{name}" : name
      targets = node.related(name)
      return miss.text(" but #{held ? "its #{held}" : "it"} has no #{name}") if targets.empty?
      return miss.text(" but no item of its #{path} passes") if targets.size > 1

      target = targets.first
      failed = filters.find { |filter| !filter.matches?(target) }
      return failed.tested(miss, path, target) if failed.is_a?(AttributeSelector | ExtensionSelector | AttributeNodeSelector)

      miss.text(" but its #{path} is ").value(target.label)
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
