module Ctt::Transforming
  class NodeIndex
    UNNAMED = "".naming.id

    @by_name : Hash(Int32, Array(Trees::Node))
    @by_node_type : Hash(Int32, Array(Trees::Node))
    @nodes : Array(Trees::Node)

    @removed = Set(UInt64).new
    @stale_names = Set(Int32).new
    @stale_types = Set(Int32).new

    def self.name_key(node : Trees::Node) : Int32
      node.match_node.try(&.given_id_key) || node.attachment.try(&.entry).try(&.[0].naming.id) || UNNAMED
    end

    def initialize(
      nodes : Array(Trees::Node),
      @root : Trees::Node? = nil,
    )
      @nodes = nodes.dup
      @by_name = nodes.group_by { |node| NodeIndex.name_key(node) }
      @by_name.delete(UNNAMED)
      @by_node_type = nodes.group_by(&.keyword_id)
    end

    def add(node : Trees::Node) : Nil
      @nodes << node
      file_name(NodeIndex.name_key(node), node)
      file(@by_node_type, node.keyword_id, node)
    end

    def rename(node : Trees::Node, was : Int32) : Nil
      unfile_name(was, node)
      file_name(NodeIndex.name_key(node), node)
    end

    def remove(node : Trees::Node) : Nil
      node.self_and_descendants.each do |gone|
        @removed << gone.object_id
        name = NodeIndex.name_key(gone)
        @stale_names << name unless name == UNNAMED
        @stale_types << gone.keyword_id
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

    private def file_name(key : Int32, node : Trees::Node) : Nil
      file(@by_name, key, node) unless key == UNNAMED
    end

    private def unfile_name(key : Int32, node : Trees::Node) : Nil
      @by_name[key]?.try(&.delete(node)) unless key == UNNAMED
    end

    private def file(bucket : Hash(Int32, Array(Trees::Node)), key : Int32, node : Trees::Node) : Nil
      (bucket[key] ||= [] of Trees::Node) << node
    end

    def candidates(selectors : Array(Syntax::Selector)) : Array(Trees::Node)
      compact
      buckets = selectors.map { |selector| bucket(selector) }
      found = buckets.any?(&.nil?) ? @nodes.dup : buckets.flat_map(&.not_nil!.to_a).uniq.sort_by!(&.index)
      root = @root
      found.unshift(root) if root && selectors.any?(&.compounds.last.any_type?)

      found
    end

    private def bucket(selector : Syntax::Selector) : Enumerable(Trees::Node)?
      best = bucket(selector.compounds.last)
      owners = selector.compounds.rindex { |compound| !owner?(compound.combinator) } || 0
      selector.compounds[owners...-1].each do |compound|
        named = compound.find(Selectors::IdSelector) || next
        next if named.prefix?

        below = (@by_name[named.id]? || [] of Trees::Node).flat_map(&.descendants)
        best = below if best.nil? || below.size < best.size
      end

      best
    end

    private def owner?(combinator : Syntax::Descendant | Syntax::Child) : Bool
      true
    end

    private def owner?(combinator : Syntax::Cross | Syntax::Sibling) : Bool
      false
    end

    def reaching(compound : Syntax::Compound) : Enumerable(Trees::Node)?
      compact

      bucket(compound)
    end

    private def bucket(compound : Syntax::Compound) : Enumerable(Trees::Node)?
      return [] of Trees::Node if compound.root?

      name = compound.find(Selectors::IdSelector)
      return @by_name[name.id]? || [] of Trees::Node if name && !name.prefix?

      type_selector = compound.find(Selectors::TypeSelector) || return nil

      @by_node_type[type_selector.id]? || [] of Trees::Node
    end
  end
end
