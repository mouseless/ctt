module Ctt::Transforming
  # Nodes bucketed by id and node type, so a rule is checked only against nodes
  # that could match it. The buckets follow the child nodes rules build.
  class NodeIndex
    @by_name : Hash(Int32, Array(Domain::Node))
    @by_node_type : Hash(Int32, Array(Domain::Node))
    @nodes : Array(Domain::Node)

    # Removed nodes, by object ID, and the buckets holding them: dropped all
    # at once when candidates are next asked for, not searched for one by
    # one, as clearing a dump-sized list needs. A removed node never comes
    # back, so a pending one is never added again.
    @removed = Set(UInt64).new
    @stale_names = Set(Int32).new
    @stale_types = Set(Int32).new

    # Nodes without a given ID share the key of `""`, which no selector
    # names: filed there, every rename would search them all.
    UNNAMED = Domain::Names.id("")

    def initialize(nodes : Array(Domain::Node))
      @nodes = nodes.dup
      @by_name = nodes.group_by(&.given_id_key)
      @by_name.delete(UNNAMED)
      @by_node_type = nodes.group_by(&.node_type_id)
    end

    # A child node a rule built.
    def add(node : Domain::Node) : Nil
      @nodes << node
      file_name(node.given_id_key, node)
      file(@by_node_type, node.node_type_id, node)
    end

    # A node whose given ID changed from `was`, as a building block gives it.
    def rename(node : Domain::Node, was : Int32) : Nil
      unfile_name(was, node)
      file_name(node.given_id_key, node)
    end

    # A child node a rule renewed, cleared or took out of a list.
    def remove(node : Domain::Node) : Nil
      node.self_and_descendants.each do |gone|
        @removed << gone.object_id
        @stale_names << gone.given_id_key unless gone.given_id_key == UNNAMED
        @stale_types << gone.node_type_id
      end
    end

    private def compact : Nil
      return if @removed.empty?

      @nodes.reject! { |node| @removed.includes?(node.object_id) }
      @stale_names.each { |key| @by_name[key]?.try(&.reject! { |node| @removed.includes?(node.object_id) }) }
      @stale_types.each { |key| @by_node_type[key]?.try(&.reject! { |node| @removed.includes?(node.object_id) }) }
      @removed.clear
      @stale_names.clear
      @stale_types.clear
    end

    private def file_name(key : Int32, node : Domain::Node) : Nil
      file(@by_name, key, node) unless key == UNNAMED
    end

    private def unfile_name(key : Int32, node : Domain::Node) : Nil
      @by_name[key]?.try(&.delete(node)) unless key == UNNAMED
    end

    private def file(bucket : Hash(Int32, Array(Domain::Node)), key : Int32, node : Domain::Node) : Nil
      (bucket[key] ||= [] of Domain::Node) << node
    end

    # Each selector of the rule narrows by the most selective part of its last
    # compound (an id, then a node type), or to the nodes below an owner it
    # names by id, whichever is smaller; a compound before a `->` is no owner.
    # In tree order, as if every node were checked.
    def candidates(rule : Syntax::Rule) : Array(Domain::Node)
      compact
      buckets = rule.selectors.map { |selector| bucket(selector) }
      return @nodes.dup if buckets.any?(&.nil?)

      buckets.flat_map(&.not_nil!.to_a).uniq.sort_by!(&.index)
    end

    private def bucket(selector : Syntax::Selector) : Enumerable(Domain::Node)?
      best = bucket(selector.compounds.last)
      owners = selector.compounds.rindex { |compound| !owner?(compound.combinator) } || 0
      selector.compounds[owners...-1].each do |compound|
        named = compound.find(Selectors::IdSelector) || next
        next if named.prefix?

        below = (@by_name[named.id]? || [] of Domain::Node).flat_map(&.descendants)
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
      # A generated ID's prefix isn't in the index of given IDs.
      name = compound.find(Selectors::IdSelector)
      return @by_name[name.id]? || [] of Domain::Node if name && !name.prefix?

      type_selector = compound.find(Selectors::TypeSelector) || return nil

      @by_node_type[type_selector.id]? || [] of Domain::Node
    end
  end
end
