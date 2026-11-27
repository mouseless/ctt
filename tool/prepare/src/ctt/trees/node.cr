module Ctt::Trees
  class Node
    def self.ref_ids(nodes : Enumerable(Node)) : Array(JSON::Any)
      nodes.map { |node| JSON::Any.new(node.ref_id) }
    end

    @shown_ids : Hash(String, String)? = nil
    @children_by_key : Hash(Int32, Array(Node))? = nil
    @generated : Id?

    getter node_type : Schemas::NodeType
    getter json : Hash(String, JSON::Any)
    getter tree_name : TreeName
    property owner : Node?
    getter attribute : String?
    getter item : Int32?
    property children = [] of Node
    property? root = false
    getter given_id_key : Int32
    getter node_type_id : Int32
    property index = 0
    getter references = {} of Int32 => Array(Node)
    getter referrers = {} of Int32 => Array(Node)
    property roots = [] of Node

    def initialize(
      @node_type : Schemas::NodeType, @json : Hash(String, JSON::Any), @tree_name : TreeName,
      @owner : Node? = nil,
      @attribute : String? = nil,
      @item : Int32? = nil,
    )
      @given_id_key = given_id.naming.id
      @node_type_id = node_type.keyword.naming.id
    end

    def given_id : String
      node_type.given_id(json) || ""
    end

    def id : Id
      given = given_id
      return Id.new(given) unless given.empty?

      @generated ||= begin
        place = "#{owner.try(&.ref_id)}/#{attribute}"
        item.try { |index| place += "/#{index}" }

        free_id(place)
      end
    end

    private def free_id(place : String) : Id
      generated = Id.generate(place)
      again = 0
      while owner.try(&.children_keyed(generated.text.naming.id).any?(&.given_id.presence))
        again += 1
        generated = Id.generate("#{place}/#{again}")
      end

      generated
    end

    def ref_id : String
      return "" if root?

      joined(owner.try(&.ref_id), id.quoted)
    end

    def shown_ref_id : String
      return "" if root?

      joined(owner.try(&.shown_ref_id), shown_id)
    end

    def shown_id : String
      return id.quoted unless id.generated?

      owner = self.owner
      return Id.shortest(roots.map(&.id))[id.text] unless owner

      owner.shown_ids[id.text]
    end

    protected def shown_ids : Hash(String, String)
      @shown_ids ||= Id.shortest(children.map(&.id))
    end

    def children_keyed(key : Int32) : Array(Node)
      (@children_by_key ||= children.group_by(&.given_id_key))[key]? || [] of Node
    end

    private def joined(owner_id : String?, own : String) : String
      owner_id.presence ? "#{owner_id}#{Id::SEPARATOR}#{own}" : own
    end

    def link(attribute_key : String, targets : Array(Node)) : Nil
      id = attribute_key.naming.id
      references[id]?.try &.each { |target| target.referrers[id]?.try(&.delete(self)) }
      references[id] = targets
      targets.each { |target| (target.referrers[id] ||= [] of Node) << self }
    end

    def self_and_descendants : Array(Node)
      nodes = [self]
      each_descendant { |node| nodes << node }

      nodes
    end

    def each_descendant(& : Node ->) : Nil
      stack = [] of Node
      children.reverse_each { |child| stack << child }
      while node = stack.pop?
        yield node
        node.children.reverse_each { |child| stack << child }
      end
    end
  end
end
