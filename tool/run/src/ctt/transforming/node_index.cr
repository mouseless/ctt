module Ctt::Transforming
  class NodeIndex
    UNNAMED = "".naming.id

    @by_name : Hash(Int32, Array(Trees::Node))
    @by_node_type : Hash(Int32, Array(Trees::Node))
    @by_attribute : Hash(Int32, Array(Trees::Node))
    @nodes : Array(Trees::Node)

    @valued = {} of Int32 => Valued
    @marked = {} of Int32 => Marked
    @anchored = {} of UInt64 => Array(Trees::Node)
    @added = [] of Trees::Node
    @removed = Set(UInt64).new
    @stale_names = Set(Int32).new
    @stale_types = Set(Int32).new
    @stale_attributes = Set(Int32).new

    def self.name_key(node : Trees::Node) : Int32
      node.match_node.try(&.given_id_key) || node.attachment.try(&.entry).try(&.[0].naming.id) || UNNAMED
    end

    def self.attribute_key(node : Trees::Node) : Int32
      node.attribute.try(&.naming.id) || UNNAMED
    end

    def initialize(
      nodes : Array(Trees::Node),
      @root : Trees::Node? = nil,
    )
      @nodes = nodes.dup
      @by_name = nodes.group_by { |node| NodeIndex.name_key(node) }
      @by_name.delete(UNNAMED)
      @by_node_type = nodes.group_by(&.keyword_id)
      @by_attribute = nodes.group_by { |node| NodeIndex.attribute_key(node) }
      nodes.each { |node| anchor(node) }
    end

    private def anchor(node : Trees::Node) : Nil
      held = node.match_node || return
      (@anchored[held.object_id] ||= [] of Trees::Node) << node unless held.same?(node)
    end

    def add(node : Trees::Node) : Nil
      @nodes << node
      @valued.each_value(&.file(node))
      @added << node
      anchor(node)
      file_name(NodeIndex.name_key(node), node)
      file(@by_node_type, node.keyword_id, node)
      file(@by_attribute, NodeIndex.attribute_key(node), node)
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
        @stale_attributes << NodeIndex.attribute_key(gone)
      end
    end

    private def compact : Nil
      return if @removed.empty?

      @nodes.reject! { |node| @removed.includes?(node.object_id) }
      @stale_names.each { |key| @by_name[key]?.try(&.reject! { |node| @removed.includes?(node.object_id) }) }
      @stale_types.each { |key| @by_node_type[key]?.try(&.reject! { |node| @removed.includes?(node.object_id) }) }
      @stale_attributes.each { |key| @by_attribute[key]?.try(&.reject! { |node| @removed.includes?(node.object_id) }) }
      @marked.each_value(&.drop(@removed))
      @removed.clear
      @stale_names.clear
      @stale_types.clear
      @stale_attributes.clear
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
      held(selector).try { |held| best = held if best.nil? || held.size < best.size }
      owners = selector.compounds.rindex { |compound| !owner?(compound.combinator) } || 0
      selector.compounds[owners...-1].each do |compound|
        named = compound.find(Selectors::IdSelector) || next
        next if named.prefix?

        below = (@by_name[named.id]? || [] of Trees::Node).flat_map(&.descendants)
        best = below if best.nil? || below.size < best.size
      end

      best
    end

    private def held(selector : Syntax::Selector) : Array(Trees::Node)?
      compounds = selector.compounds
      return nil unless compounds.size > 1 && compounds.last.combinator.is_a?(Syntax::Child)

      part = compounds[-2].pseudo_node || return nil
      @by_attribute[part.name.naming.id]? || [] of Trees::Node
    end

    private def owner?(combinator : Syntax::Descendant | Syntax::Child) : Bool
      true
    end

    private def owner?(combinator : Syntax::Cross | Syntax::Sibling) : Bool
      false
    end

    def rooted?(root : Trees::Node) : Bool
      @root.try(&.same?(root)) || false
    end

    def holding(name : String, text : String) : Array(Trees::Node)?
      compact
      id = name.naming.id
      valued = @valued[id]?
      valued = @valued[id] = Valued.new(name, @nodes) unless valued && valued.written == Trees::Node.written(id)

      valued.holding(text)
    end

    def reaching(compound : Syntax::Compound) : Enumerable(Trees::Node)?
      compact

      bucket(compound)
    end

    private def bucket(compound : Syntax::Compound) : Enumerable(Trees::Node)?
      return [] of Trees::Node if compound.root?

      name = compound.find(Selectors::IdSelector)
      return @by_name[name.id]? || [] of Trees::Node if name && !name.prefix?

      type_id = compound.find(Selectors::TypeSelector).try(&.id)
      marked(compound, type_id) || type_id.try { |id| @by_node_type[id]? || [] of Trees::Node }
    end

    private def marked(compound : Syntax::Compound, type_id : Int32?) : Array(Trees::Node)?
      mark = compound.find(Selectors::ExtensionSelector) || return nil

      (@marked[mark.name.naming.id] ||= Marked.new(mark.name, @nodes, @added, @anchored)).nodes(type_id)
    end

    class Marked
      @nodes = [] of Trees::Node
      @by_type = {} of Int32 => Array(Trees::Node)
      @held = Set(UInt64).new
      @log : Array(Trees::Node)
      @seen : Int32
      @filed : Int32

      def initialize(
        @name : String,
        nodes : Array(Trees::Node),
        @added : Array(Trees::Node),
        @anchored : Hash(UInt64, Array(Trees::Node)),
      )
        @log = Trees::Node.watch(@name.naming.id)
        @seen = @log.size
        @filed = @added.size
        nodes.each { |node| file(node) }
      end

      def nodes(type_id : Int32?) : Array(Trees::Node)
        catch_up
        type_id ? @by_type[type_id]? || [] of Trees::Node : @nodes
      end

      def file(node : Trees::Node) : Nil
        return if !marks?(node.match_node || node) || @held.includes?(node.object_id)

        @held << node.object_id
        @nodes << node
        (@by_type[node.keyword_id] ||= [] of Trees::Node) << node
      end

      def drop(removed : Set(UInt64)) : Nil
        @nodes.reject! { |node| removed.includes?(node.object_id) }
        @by_type.each_value(&.reject! { |node| removed.includes?(node.object_id) })
      end

      private def catch_up : Nil
        while @filed < @added.size
          added = @added[@filed]
          @filed += 1
          file(added) unless added.removed?
        end
        while @seen < @log.size
          written = @log[@seen]
          @seen += 1
          file(written) if written.match_node.nil? || written.match_node.same?(written)
          @anchored[written.object_id]?.try &.each { |node| file(node) }
        end
      end

      private def marks?(node : Trees::Node) : Bool
        attribute = node.node_type.attribute_named(@name)
        return true if attribute && (attribute.holds_nodes? || attribute.attribute_type.ref?)

        node.parent?(@name) || Selectors::AttributeSelector.truthy?(node, @name)
      end
    end

    class Valued
      getter written : Int32

      @by_text = {} of String => Array(Trees::Node)
      @unsure = false

      def initialize(@name : String, nodes : Array(Trees::Node))
        @written = Trees::Node.written(@name.naming.id)
        nodes.each { |node| file(node) }
      end

      def file(node : Trees::Node) : Nil
        return @unsure = true unless plain?(node)

        text = node.value_named(@name).try(&.as_s?) || return
        (@by_text[text] ||= [] of Trees::Node) << node
      end

      def holding(text : String) : Array(Trees::Node)?
        @unsure ? nil : @by_text[text]? || [] of Trees::Node
      end

      private def plain?(node : Trees::Node) : Bool
        return false unless node.match_node.same?(node)
        return false if node.node_type.id?(@name)

        !node.node_type.attribute_named(@name).try(&.attribute_type.ref?)
      end
    end
  end
end
