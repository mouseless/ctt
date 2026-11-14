module Ctt::Transforming
  # Nodes bucketed by id and node type, so a rule is checked only against nodes
  # that could match it. The buckets follow the child nodes rules build.
  class NodeIndex
    @by_name : Hash(Int32, Array(Domain::Node))
    @by_node_type : Hash(Int32, Array(Domain::Node))
    @nodes : Array(Domain::Node)

    def initialize(nodes : Array(Domain::Node))
      @nodes = nodes.dup
      @by_name = nodes.group_by(&.given_id_key)
      @by_node_type = nodes.group_by(&.node_type_id)
    end

    # A child node a rule built.
    def add(node : Domain::Node) : Nil
      @nodes << node
      (@by_name[node.given_id_key] ||= [] of Domain::Node) << node
      (@by_node_type[node.node_type_id] ||= [] of Domain::Node) << node
    end

    # A node whose given ID changed from `was`, as a building block gives it.
    def rename(node : Domain::Node, was : Int32) : Nil
      @by_name[was]?.try(&.delete(node))
      (@by_name[node.given_id_key] ||= [] of Domain::Node) << node
    end

    # A child node a rule renewed, cleared or took out of a list, and the
    # nodes under it.
    def remove(node : Domain::Node) : Nil
      node.self_and_descendants.each do |gone|
        @nodes.delete(gone)
        @by_name[gone.given_id_key]?.try(&.delete(gone))
        @by_node_type[gone.node_type_id]?.try(&.delete(gone))
      end
    end

    # Each selector of the rule narrows by the most selective part of its last
    # compound (an id, then a node type), or to the nodes
    # below an owner it names by id, whichever is smaller; a compound before
    # a `->` is no owner. In tree order, as if every node were checked.
    def candidates(rule : Syntax::Rule) : Array(Domain::Node)
      buckets = rule.selectors.map { |selector| bucket(selector) }
      return @nodes.dup if buckets.any?(&.nil?)

      buckets.flat_map(&.not_nil!.to_a).uniq.sort_by!(&.index)
    end

    private def bucket(selector : Syntax::Selector) : Enumerable(Domain::Node)?
      best = bucket(selector.compounds.last)
      owners = selector.compounds.rindex { |compound| !owner?(compound.combinator) } || 0
      selector.compounds[owners...-1].each do |compound|
        named = compound.simple_selectors.find(&.is_a?(Selectors::IdSelector)) || next
        next if named.as(Selectors::IdSelector).prefix?

        below = (@by_name[named.id]? || [] of Domain::Node).flat_map { |owner| owner.self_and_descendants[1..] }
        best = below if best.nil? || below.size < best.size
      end

      best
    end

    # Whether the compound before one joined so matches an owner of its node.
    private def owner?(combinator : Syntax::Descendant | Syntax::Child) : Bool
      true
    end

    private def owner?(combinator : Syntax::Cross) : Bool
      false
    end

    private def bucket(compound : Syntax::Compound) : Enumerable(Domain::Node)?
      simple_selectors = compound.simple_selectors
      # A generated ID's prefix isn't in the index of given IDs.
      name = simple_selectors.find(&.is_a?(Selectors::IdSelector))
      if name && !name.as(Selectors::IdSelector).prefix?
        return @by_name[name.id]? || [] of Domain::Node
      end

      node_type = simple_selectors.find(&.is_a?(Selectors::TypeSelector))
      node_type.try { |simple_selector| @by_node_type[simple_selector.id]? || [] of Domain::Node }
    end
  end
end
