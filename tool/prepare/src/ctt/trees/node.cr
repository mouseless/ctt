module Ctt::Trees
  class Node
    NO_NODES = [] of Node

    @shown_ids : Hash(String, String)? = nil
    @children_by_key : Hash(Int32, Array(Node))? = nil
    @generated : Id?
    @ref_id : String? = nil
    @links : CrossLinks::Links? = nil
    @children : Array(Node)? = nil
    @roots : Array(Node)? = nil

    getter node_type : Schemas::NodeType
    getter json : Hash(String, JSON::Any)
    property owner : Node?
    getter attribute : String?
    getter item : Int32?
    property? root = false
    getter given_id_key : Int32
    property index = 0
    setter children : Array(Node)?
    setter roots : Array(Node)?

    delegate link, to: links

    def initialize(
      @node_type : Schemas::NodeType, @json : Hash(String, JSON::Any), @tree_name : TreeName,
      @owner : Node? = nil,
      @attribute : String? = nil,
      @item : Int32? = nil,
    )
      @given_id_key = given_id.naming.id
    end

    def children : Array(Node)
      @children || NO_NODES
    end

    def roots : Array(Node)
      @roots || NO_NODES
    end

    def adopt(child : Node) : Nil
      (@children ||= [] of Node) << child
    end

    def given_id : String
      node_type.given_id(json) || ""
    end

    def id : Id
      given = given_id
      return Id.new(given) unless given.empty? && !root?

      @generated ||= begin
        place = "#{owner.try(&.ref_id)}/#{attribute}"
        item.try { |index| place += "/#{index}" }

        free_id(place)
      end
    end

    def free_id(place : String) : Id
      Id.free(place) { |generated| given_by_sibling?(generated) }
    end

    private def given_by_sibling?(generated : Id) : Bool
      owner.try(&.children_keyed(generated.text.naming.id).any?(&.given_id.presence)) || false
    end

    def ref_id : String
      return "" if root?

      @ref_id ||= Id.joined(owner.try(&.ref_id), id.quoted)
    end

    def forget_ref_ids : Nil
      return unless @ref_id

      @ref_id = nil
      children.each(&.forget_ref_ids)
    end

    def shown_ref_id : String
      return "" if root?

      Id.joined(owner.try(&.shown_ref_id), shown_id)
    end

    def shown_id : String
      return id.quoted unless id.generated?

      owner = self.owner
      return Id.shortest(roots.map(&.id))[id.text] unless owner

      owner.shown_ids[id.text]? || id.text
    end

    protected def shown_ids : Hash(String, String)
      @shown_ids ||= Id.shortest(children.map(&.id))
    end

    def children_keyed(key : Int32) : Array(Node)
      (@children_by_key ||= children.group_by(&.given_id_key))[key]? || [] of Node
    end

    def links : CrossLinks::Links
      @links ||= CrossLinks::Links.new(self)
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
