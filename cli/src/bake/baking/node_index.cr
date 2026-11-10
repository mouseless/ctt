module Bake::Baking
  # Nodes bucketed by id, kind and annotation, so a rule is checked only
  # against nodes that could match it. Annotation buckets follow the run.
  class NodeIndex
    @by_name : Hash(Int32, Array(Domain::Node))
    @by_kind : Hash(Int32, Array(Domain::Node))
    @by_annotation = {} of Int32 => Set(Domain::Node)
    @nodes : Array(Domain::Node)

    def initialize(nodes : Array(Domain::Node))
      @nodes = nodes.dup
      @by_name = nodes.group_by(&.name_id)
      @by_kind = nodes.group_by(&.kind_id)
      nodes.each { |node| node.annotations.each { |entry| annotated(node, entry.id) } }
    end

    # A child node a rule built.
    def add(node : Domain::Node) : Nil
      @nodes << node
      (@by_name[node.name_id] ||= [] of Domain::Node) << node
      (@by_kind[node.kind_id] ||= [] of Domain::Node) << node
    end

    # A child node a rule renewed or cleared, and the nodes under it.
    def remove(node : Domain::Node) : Nil
      node.self_and_descendants.each do |gone|
        @nodes.delete(gone)
        @by_name[gone.name_id]?.try(&.delete(gone))
        @by_kind[gone.kind_id]?.try(&.delete(gone))
      end
    end

    def annotated(node : Domain::Node, id : Int32) : Nil
      (@by_annotation[id] ||= Set(Domain::Node).new) << node
    end

    # The nodes with the annotation, in tree order.
    def annotated_with(id : Int32) : Array(Domain::Node)
      (@by_annotation[id]?.try(&.to_a) || [] of Domain::Node).sort_by!(&.index)
    end

    def unannotated(node : Domain::Node, id : Int32) : Nil
      @by_annotation[id]?.try(&.delete(node))
    end

    # Each selector of the rule narrows by the most selective part of its last
    # compound (an id, then an annotation, then a kind), or to the nodes
    # below an owner it names by id, whichever is smaller. In tree order, as
    # if every node were checked.
    def candidates(rule : Syntax::Rule) : Array(Domain::Node)
      buckets = rule.selectors.map { |selector| bucket(selector) }
      return @nodes.dup if buckets.any?(&.nil?)

      buckets.flat_map(&.not_nil!.to_a).uniq.sort_by!(&.index)
    end

    private def bucket(selector : Syntax::Selector) : Enumerable(Domain::Node)?
      best = bucket(selector.compounds.last)
      selector.compounds[0...-1].each do |compound|
        named = compound.filters.find(&.is_a?(Filters::NameFilter)) || next
        below = (@by_name[named.id]? || [] of Domain::Node).flat_map { |owner| owner.self_and_descendants[1..] }
        best = below if best.nil? || below.size < best.size
      end

      best
    end

    private def bucket(compound : Syntax::Compound) : Enumerable(Domain::Node)?
      filters = compound.filters
      if name = filters.find(&.is_a?(Filters::NameFilter))
        return @by_name[name.id]? || [] of Domain::Node
      end

      if marker = filters.find(&.is_a?(Filters::AnnotationFilter))
        return @by_annotation[marker.id]? || [] of Domain::Node
      end

      kind = filters.find(&.is_a?(Filters::KindFilter))
      kind.try { |filter| @by_kind[filter.id]? || [] of Domain::Node }
    end
  end
end
