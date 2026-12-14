module Ctt::CrossLinks
  record RelationConflict,
    node : Trees::Node,
    attribute : Attributes::Attribute,
    target : Trees::Node,
    named : Trees::Node

  class BindRelations
    @relations = {} of String => Array(Attributes::Attribute)

    getter? built = false

    def initialize(@nodes : Array(Trees::Node), &@build : Trees::Node, String -> Trees::Node)
    end

    def execute : Array(RelationConflict)
      conflicts = [] of RelationConflict
      @nodes.each do |node|
        relations(node.node_type).each do |attribute|
          node.refs(attribute.key).each do |target|
            bind(node, attribute, target).try { |conflict| conflicts << conflict }
          end
        end
      end

      conflicts
    end

    private def relations(node_type : Schemas::NodeType) : Array(Attributes::Attribute)
      @relations[node_type.name] ||= node_type.attributes.values.select(&.relation)
    end

    private def bind(
      node : Trees::Node,
      attribute : Attributes::Attribute,
      target : Trees::Node,
    ) : RelationConflict?
      relation = attribute.relation.not_nil!
      relation.role.try { |role| give_role(target, role) }
      opposite = relation.opposite || return nil

      relation.opposite_role.try { |role| give_role(node, role) }

      bind_back(node, attribute, target, opposite)
    end

    private def give_role(node : Trees::Node, role : String) : Nil
      attribute_key = node.node_type.attribute_key(role) || return
      node.give_role(attribute_key)

      return node[attribute_key] = true if node.node_type.attribute(attribute_key).try(&.attribute_type.mark?)
      return if node.held_child(attribute_key)

      @built = true
      node.add_child(@build.call(node, attribute_key))
    end

    private def bind_back(
      node : Trees::Node,
      attribute : Attributes::Attribute,
      target : Trees::Node,
      opposite : String,
    ) : RelationConflict?
      back_key = target.node_type.attribute_key(opposite) || return nil
      return bind_listed(node, target, back_key) unless target.node_type.single?(back_key)

      named = target.refs(back_key).first?
      return nil if named.same?(node)
      return RelationConflict.new(node, attribute, target, named) if named

      target.link(back_key, [node])
    end

    private def bind_listed(node : Trees::Node, target : Trees::Node, back_key : String) : Nil
      return if node.links.referrers[back_key.naming.id]?.try(&.includes?(target))

      target.add_link(back_key, node)
    end
  end
end
