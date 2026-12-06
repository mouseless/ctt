module Ctt::CrossLinks
  class RelationWrite
    @held : Array(Trees::Node)

    def initialize(
      @node : Trees::Node,
      @attribute : Attributes::Attribute,
      @declaration : Declarations::Declaration,
      @state : Transforming::RunState,
    )
      @held = @node.refs(@attribute.key).dup
    end

    def execute : Nil
      relation = @attribute.relation.not_nil!
      now = @node.refs(@attribute.key)
      (@held - now).each { |target| unbind(relation, target) }
      (now - @held).each { |target| bind(relation, target) }

      relation.opposite_role.try { |role| now.empty? ? take_role(@node, role) : give_role(@node, role) }
    end

    private def unbind(relation : Attributes::Relation, target : Trees::Node) : Nil
      relation.opposite.try do |opposite|
        target.node_type.attribute_key(opposite).try { |back_key| drop_ref(target, back_key, @node, opposite) }
      end

      relation.role.try { |role| take_role(target, role) }
    end

    private def bind(relation : Attributes::Relation, target : Trees::Node) : Nil
      relation.role.try { |role| give_role(target, role) }
      opposite = relation.opposite || return
      back_key = target.node_type.attribute_key(opposite) || return
      single = target.node_type.attribute(back_key).try(&.collection.single?)
      return link_back(target, back_key, opposite) { target.add_link(back_key, @node) } unless single

      displaced = target.refs(back_key).first?
      return if displaced.same?(@node)

      link_back(target, back_key, opposite) { target.link(back_key, [@node]) }
      displaced.try { |other| displace(other, relation, target) }
    end

    private def link_back(target : Trees::Node, back_key : String, opposite : String, &) : Nil
      return if @node.links.referrers[back_key.naming.id]?.try(&.includes?(target))

      @state.history.start_attribute(target, opposite)
      yield
      record(target, opposite, Transforming::Action::Edit, target[back_key]?.try(&.to_json))
    end

    private def displace(other : Trees::Node, relation : Attributes::Relation, target : Trees::Node) : Nil
      drop_ref(other, @attribute.key, target, @declaration.name)
      return unless other.refs(@attribute.key).empty?

      relation.opposite_role.try { |role| take_role(other, role) }
    end

    private def drop_ref(node : Trees::Node, attribute_key : String, target : Trees::Node, name : String) : Nil
      return unless holds?(node, attribute_key, target)

      @state.history.start_attribute(node, name)
      @state.earlier.keep(node, attribute_key) { node[attribute_key]? }
      node.remove_link(attribute_key, target)
      record(node, name, Transforming::Action::Remove, Trees::Refs.new([target]).ids.first.to_json)
    end

    private def record(
      node : Trees::Node,
      name : String,
      action : Transforming::Action,
      value : String? = nil,
      built : Trees::Node? = nil,
    ) : Nil
      @state.history.record_far(node, @declaration, @node, name, action, value, built)
    end

    private def holds?(node : Trees::Node, attribute_key : String, target : Trees::Node) : Bool
      single = node.node_type.attribute(attribute_key).try(&.collection.single?)
      return node.refs(attribute_key).includes?(target) if single

      target.links.referrers[attribute_key.naming.id]?.try(&.includes?(node)) || false
    end

    private def give_role(node : Trees::Node, role : String) : Nil
      attribute_key = node.node_type.attribute_key(role) || return
      attribute = node.node_type.attribute(attribute_key).not_nil!
      marks = attribute.attribute_type.mark?
      return if marks ? node[attribute_key]?.try(&.as_bool?) : node.held_child(attribute_key)

      node.give_role(attribute_key)
      @state.history.start_attribute(node, role)
      return mark(node, attribute_key, role) if marks

      child = @state.tree.schema.node_type(attribute) || return
      built = @state.tree.build(child, node, attribute_key, filled: true)

      record(node, role, Transforming::Action::Add, built: built)
    end

    private def mark(node : Trees::Node, attribute_key : String, role : String) : Nil
      @state.earlier.keep(node, attribute_key) { node[attribute_key]? }
      node[attribute_key] = true
      record(node, role, Transforming::Action::Add)
    end

    private def take_role(node : Trees::Node, role : String) : Nil
      attribute_key = node.node_type.attribute_key(role) || return
      return unless node.role_given?(attribute_key) && !holds_role?(node, role)

      node.forget_role(attribute_key)
      @state.history.start_attribute(node, role)
      record(node, role, Transforming::Action::Remove)
      node.held_child(attribute_key).try { |child| return @state.tree.remove([child]) }

      @state.earlier.keep(node, attribute_key) { node[attribute_key]? }
      node.delete(attribute_key)
    end

    private def holds_role?(node : Trees::Node, role : String) : Bool
      node.node_type.attributes.each_value.any? do |held|
        held.relation.try(&.opposite_role) == role && !node.refs(held.key).empty?
      end || reached_as?(node, role)
    end

    private def reached_as?(node : Trees::Node, role : String) : Bool
      node.links.referrers.any? do |id, referrers|
        referrers.any? { |referrer| gives?(referrer, id, role) }
      end
    end

    private def gives?(referrer : Trees::Node, id : Int32, role : String) : Bool
      referrer.node_type.attributes.each_value.any? do |held|
        held.key.naming.id == id && held.relation.try(&.role) == role
      end
    end
  end
end
