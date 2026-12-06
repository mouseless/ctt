module Ctt::CrossLinks
  record WrongReference, node : Trees::Node, attribute : Attributes::Attribute, target : Trees::Node
  record DanglingReference, node : Trees::Node, attribute : Attributes::Attribute, ref_id : String

  class Links
    def self.ref_ids(nodes : Enumerable(Trees::Node)) : Array(Trees::Value)
      nodes.map { |node| Trees::Value.new(node.ref_id) }
    end

    def self.resolve(nodes : Array(Trees::Node)) : {Array(WrongReference), Array(DanglingReference)}
      wrong = [] of WrongReference
      dangling = [] of DanglingReference
      return {wrong, dangling} if nodes.none?(&.node_type.attributes.each_value.any?(&.attribute_type.ref?))

      by_id = nodes.index_by(&.ref_id)
      nodes.each do |node|
        node.node_type.attributes.each_value do |attribute|
          next unless attribute.attribute_type.ref?

          attribute_key = attribute.key
          case held = node.values[attribute_key]?
          when Trees::Refs
            targets = held.nodes
          when Trees::Value
            ids = held.as_a?.try(&.compact_map(&.as_s?)) || [held.as_s? || next]
            ids.each { |id| dangling << DanglingReference.new(node, attribute, id) unless named(by_id, id) }
            targets = ids.compact_map { |id| named(by_id, id) }.uniq
          else
            next
          end
          targets.each do |target|
            wrong << WrongReference.new(node, attribute, target) unless target.node_type.name == attribute.node_type
          end

          next node.delete(attribute_key) if targets.empty? && held.is_a?(Trees::Value) && !held.as_a?

          node.link(attribute_key, targets)
        end
      end

      {wrong, dangling}
    end

    private def self.named(by_id : Hash(String, Trees::Node), ref_id : String) : Trees::Node?
      Trees::Id.canonical(ref_id).try { |canonical| by_id[canonical]? }
    end

    getter referrers = {} of Int32 => Array(Trees::Node)

    def initialize(@node : Trees::Node)
    end
  end
end
