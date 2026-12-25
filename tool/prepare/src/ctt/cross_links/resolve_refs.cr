module Ctt::CrossLinks
  record WrongReference, node : Trees::Node, attribute : Attributes::Attribute, target : Trees::Node
  record DanglingReference, node : Trees::Node, attribute : Attributes::Attribute, ref_id : String

  class ResolveRefs
    @wrong = [] of WrongReference
    @dangling = [] of DanglingReference

    def initialize(root : Trees::Node, @nodes : Array(Trees::Node))
      @by_ref_id = Trees::RefIndex(Trees::Node).new(root)
    end

    def execute : {Array(WrongReference), Array(DanglingReference)}
      @nodes.each do |node|
        node.node_type.refs.each { |attribute| resolve(node, attribute) }
      end

      {@wrong, @dangling}
    end

    private def resolve(node : Trees::Node, attribute : Attributes::Attribute) : Nil
      attribute_key = attribute.key
      case held = node.values[attribute_key]?
      when Trees::Refs
        targets = held.nodes
      when Trees::Value
        ids = held.as_a?.try(&.compact_map(&.as_s?)) || [held.as_s? || return]
        targets = ids.compact_map do |id|
          @by_ref_id[id]?.tap { |found| @dangling << DanglingReference.new(node, attribute, id) unless found }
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
  end
end
