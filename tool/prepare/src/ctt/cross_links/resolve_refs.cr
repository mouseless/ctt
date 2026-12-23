module Ctt::CrossLinks
  record WrongReference, node : Trees::Node, attribute : Attributes::Attribute, target : Trees::Node
  record DanglingReference, node : Trees::Node, attribute : Attributes::Attribute, ref_id : String

  class ResolveRefs
    @wrong = [] of WrongReference
    @dangling = [] of DanglingReference
    @by_id = {} of String => Trees::Node

    def initialize(@nodes : Array(Trees::Node))
    end

    def execute : {Array(WrongReference), Array(DanglingReference)}
      return {@wrong, @dangling} unless refs?

      @by_id = @nodes.index_by(&.ref_id)
      @nodes.each do |node|
        node.node_type.attributes.each_value do |attribute|
          resolve(node, attribute) if attribute.attribute_type.ref?
        end
      end

      {@wrong, @dangling}
    end

    private def refs? : Bool
      by_type = {} of String => Bool
      @nodes.any? do |node|
        node_type = node.node_type
        by_type.fetch(node_type.name) do
          by_type[node_type.name] = node_type.attributes.each_value.any?(&.attribute_type.ref?)
        end
      end
    end

    private def resolve(node : Trees::Node, attribute : Attributes::Attribute) : Nil
      attribute_key = attribute.key
      case held = node.values[attribute_key]?
      when Trees::Refs
        targets = held.nodes
      when Trees::Value
        ids = held.as_a?.try(&.compact_map(&.as_s?)) || [held.as_s? || return]
        targets = ids.compact_map do |id|
          named(id).tap { |found| @dangling << DanglingReference.new(node, attribute, id) unless found }
        end.uniq!
      else
        return
      end

      pointing = attribute.pointing.not_nil!
      targets.each do |target|
        @wrong << WrongReference.new(node, attribute, target) unless pointing.holds?(target.node_type.name)
      end

      return node.delete(attribute_key) if targets.empty? && held.is_a?(Trees::Value) && !held.as_a?

      node.link(attribute_key, targets)
    end

    private def named(ref_id : String) : Trees::Node?
      Trees::Id.canonical(ref_id).try { |canonical| @by_id[canonical]? }
    end
  end
end
