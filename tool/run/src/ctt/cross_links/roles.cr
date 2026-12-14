module Ctt::CrossLinks
  class Roles
    @related = {} of String => Bool

    def initialize(@node : Trees::Node, @declaration : Declarations::Declaration, @state : Transforming::RunState)
    end

    def release(nodes : Array(Trees::Node), &) : Nil
      below = nodes.flat_map(&.self_and_descendants)
      bound = below.select { |node| bound?(node) }
      if bound.empty?
        yield

        return
      end

      gone = below.to_set
      left = bound.flat_map { |node| far_ends(node, gone) + owners(node, gone) }
      yield

      left.each { |(node, role)| take(node, role) }
    end

    def give(node : Trees::Node, role : String) : Nil
      attribute_key = node.node_type.attribute_key(role) || return
      attribute = node.node_type.attribute(attribute_key).not_nil!
      marks = attribute.attribute_type.mark?
      return if marks ? node[attribute_key]?.try(&.as_bool?) : node.held_child(attribute_key)

      node.give_role(attribute_key)
      @state.history.start_attribute(node, role)
      return mark(node, attribute_key, role) if marks

      child = @state.tree.schema.node_types(attribute).first? || return
      built = @state.tree.build(child, node, attribute_key, filled: true)

      record(node, role, Transforming::Action::Add, built: built)
    end

    def take(node : Trees::Node, role : String) : Nil
      attribute_key = node.node_type.attribute_key(role) || return
      return unless node.role_given?(attribute_key) && !holds?(node, role)

      node.forget_role(attribute_key)
      @state.history.start_attribute(node, role)
      record(node, role, Transforming::Action::Remove)
      node.held_child(attribute_key).try { |child| return release([child]) { @state.tree.remove([child]) } }

      @state.earlier.keep(node, attribute_key) { node[attribute_key]? }
      node.delete(attribute_key)
    end

    def record(
      node : Trees::Node,
      name : String,
      action : Transforming::Action,
      value : String? = nil,
      built : Trees::Node? = nil,
    ) : Nil
      @state.history.record_far(node, @declaration, @node, name, action, value, built)
    end

    private def bound?(node : Trees::Node) : Bool
      related?(node.node_type) || node.links?.try { |links| !links.referrers.empty? } || false
    end

    private def related?(node_type : Schemas::NodeType) : Bool
      @related.fetch(node_type.name) do
        @related[node_type.name] = node_type.attributes.each_value.any? { |held| !held.relation.try(&.role).nil? }
      end
    end

    private def far_ends(node : Trees::Node, gone : Set(Trees::Node)) : Array({Trees::Node, String})
      node.node_type.attributes.each_value.flat_map do |held|
        role = held.relation.try(&.role) || next [] of {Trees::Node, String}
        node.refs(held.key).reject(&.in?(gone)).map { |target| {target, role} }
      end.to_a
    end

    private def owners(node : Trees::Node, gone : Set(Trees::Node)) : Array({Trees::Node, String})
      node.links.referrers.flat_map do |id, referrers|
        referrers.reject(&.in?(gone)).compact_map do |referrer|
          role = relation(referrer, id).try(&.opposite_role) || next
          {referrer, role}
        end
      end
    end

    private def mark(node : Trees::Node, attribute_key : String, role : String) : Nil
      @state.earlier.keep(node, attribute_key) { node[attribute_key]? }
      node[attribute_key] = true
      record(node, role, Transforming::Action::Add)
    end

    private def holds?(node : Trees::Node, role : String) : Bool
      node.node_type.attributes.each_value.any? do |held|
        held.relation.try(&.opposite_role) == role && !node.refs(held.key).empty?
      end || reached_as?(node, role)
    end

    private def reached_as?(node : Trees::Node, role : String) : Bool
      referrers = node.links.referrers
      @state.tree.schema.role_ids(role).any? do |id|
        referrers[id]?.try(&.any? { |referrer| !referrer.removed? && relation(referrer, id).try(&.role) == role })
      end
    end

    private def relation(referrer : Trees::Node, id : Int32) : Attributes::Relation?
      referrer.node_type.attributes.each_value.find { |held| held.key.naming.id == id }.try(&.relation)
    end
  end
end
