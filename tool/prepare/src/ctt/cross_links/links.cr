module Ctt::CrossLinks
  record WrongReference, node : Trees::Node, attribute : Attributes::Attribute, target : Trees::Node
  record DanglingReference, node : Trees::Node, attribute : Attributes::Attribute, ref_id : String

  class Links
    def self.ref_ids(nodes : Enumerable(Trees::Node)) : Array(JSON::Any)
      nodes.map { |node| JSON::Any.new(node.ref_id) }
    end

    def self.resolve(nodes : Array(Trees::Node)) : {Array(WrongReference), Array(DanglingReference)}
      wrong = [] of WrongReference
      dangling = [] of DanglingReference
      return {wrong, dangling} if nodes.none?(&.node_type.attributes.each_value.any?(&.attribute_type.ref?))

      by_id = nodes.index_by(&.ref_id)
      nodes.each do |node|
        node.node_type.attributes.each_value do |attribute|
          next unless attribute.attribute_type.ref?

          pointed = attribute.node_type
          attribute_key = attribute.key
          value = node.json[attribute_key]? || next
          ids = value.as_a?.try(&.compact_map(&.as_s?)) || [value.as_s? || next]
          ids.each { |id| dangling << DanglingReference.new(node, attribute, id) unless named(by_id, id) }
          targets = ids.compact_map { |id| named(by_id, id) }.uniq
          targets.each do |target|
            wrong << WrongReference.new(node, attribute, target) unless target.node_type.name == pointed
          end

          if value.as_a?
            node.json[attribute_key] = JSON::Any.new(ref_ids(targets))
          elsif targets.empty?
            node.json.delete(attribute_key)
          end

          node.link(attribute_key, targets)
        end
      end

      {wrong, dangling}
    end

    private def self.named(by_id : Hash(String, Trees::Node), ref_id : String) : Trees::Node?
      Trees::Id.canonical(ref_id).try { |canonical| by_id[canonical]? }
    end

    getter references = {} of Int32 => Array(Trees::Node)
    getter referrers = {} of Int32 => Array(Trees::Node)

    def initialize(@node : Trees::Node)
    end

    def link(attribute_key : String, targets : Array(Trees::Node)) : Nil
      id = attribute_key.naming.id
      references[id]?.try &.each { |target| target.links.referrers[id]?.try(&.delete(@node)) }
      references[id] = targets
      targets.each { |target| (target.links.referrers[id] ||= [] of Trees::Node) << @node }
    end
  end
end
