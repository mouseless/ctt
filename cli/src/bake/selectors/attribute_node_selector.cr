require "./simple_selector"

module Bake::Selectors
  # `[base.entity]`, `[method#update]`, `[property-type[is-enum]]`: the node
  # a field references, its child node, one item of its list, or the parent,
  # by its node type, tested like a node, brackets included.
  struct AttributeNodeSelector < SimpleSelector
    # How it's written, so a miss quotes it so: `[a.b]` or `.a(...)`.
    enum Form
      Bracket
      Call
    end

    getter simple_selectors : Array(SimpleSelector)
    getter form : Form

    def initialize(
      name : String,
      position : Position,
      @simple_selectors : Array(SimpleSelector),
      @form : Form = Form::Bracket,
    )
      super(name, position)
    end

    def matches?(node : Domain::Node) : Bool
      node.related(name).any? { |target| simple_selectors.all?(&.matches?(target)) }
    end

    # On the one node it reaches, a failing field, mark or nested selector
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
      failed = simple_selectors.find { |simple_selector| !simple_selector.matches?(target) }
      if failed.is_a?(AttributeSelector | ExtensionSelector | AttributeNodeSelector)
        return failed.tested(miss, path, target)
      end

      miss.text(" but its #{path} is ").value(target.label)
    end

    def to_s(io : IO) : Nil
      if form.call?
        io << '.' << name << '('
        simple_selectors.each(&.to_s(io))
        io << ')'
      else
        io << '[' << name
        simple_selectors.each(&.to_s(io))
        io << ']'
      end
    end
  end
end
