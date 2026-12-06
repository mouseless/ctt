module Ctt::CrossLinks
  class RelationWrite
    @held : Array(Trees::Node)
    @roles : Roles

    def initialize(
      @node : Trees::Node,
      @attribute : Attributes::Attribute,
      @declaration : Declarations::Declaration,
      @state : Transforming::RunState,
    )
      @held = @node.refs(@attribute.key).dup
      @roles = Roles.new(@node, @declaration, @state)
    end

    def execute : Nil
      relation = @attribute.relation.not_nil!
      now = @node.refs(@attribute.key)
      (@held - now).each { |target| unbind(relation, target) }
      (now - @held).each { |target| bind(relation, target) }

      relation.opposite_role.try { |role| now.empty? ? @roles.take(@node, role) : @roles.give(@node, role) }
    end

    private def unbind(relation : Attributes::Relation, target : Trees::Node) : Nil
      relation.opposite.try do |opposite|
        target.node_type.attribute_key(opposite).try { |back_key| drop_ref(target, back_key, @node, opposite) }
      end

      relation.role.try { |role| @roles.take(target, role) }
    end

    private def bind(relation : Attributes::Relation, target : Trees::Node) : Nil
      relation.role.try { |role| @roles.give(target, role) }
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
      @roles.record(target, opposite, Transforming::Action::Edit, target[back_key]?.try(&.to_json))
    end

    private def displace(other : Trees::Node, relation : Attributes::Relation, target : Trees::Node) : Nil
      drop_ref(other, @attribute.key, target, @declaration.name)
      return unless other.refs(@attribute.key).empty?

      relation.opposite_role.try { |role| @roles.take(other, role) }
    end

    private def drop_ref(node : Trees::Node, attribute_key : String, target : Trees::Node, name : String) : Nil
      return unless holds?(node, attribute_key, target)

      @state.history.start_attribute(node, name)
      @state.earlier.keep(node, attribute_key) { node[attribute_key]? }
      node.remove_link(attribute_key, target)
      @roles.record(node, name, Transforming::Action::Remove, Trees::Refs.new([target]).ids.first.to_json)
    end

    private def holds?(node : Trees::Node, attribute_key : String, target : Trees::Node) : Bool
      single = node.node_type.attribute(attribute_key).try(&.collection.single?)
      return node.refs(attribute_key).includes?(target) if single

      target.links.referrers[attribute_key.naming.id]?.try(&.includes?(node)) || false
    end
  end
end
