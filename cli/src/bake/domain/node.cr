module Bake::Domain
  # A node of a node type, wrapping its own JSON object: edits change the JSON,
  # which is what the tree exports. Only a node type declaring `id` gives its
  # nodes an ID; any other node gets one generated from its owner and its
  # place there, `attribute`, and `item` in a list.
  class Node
    getter node_type : NodeType
    getter json : Hash(String, JSON::Any)
    getter owner : Node?
    # The owner's key holding this node.
    getter attribute : String?
    # Its number in that key's list, for a list item.
    getter item : Int32?
    # The block that added it, for a list item a rule added.
    property block : Position? = nil
    getter children = [] of Node
    # Its given ID's, kept up as the block building the node gives one.
    getter given_id_key : Int32
    getter node_type_id : Int32
    # The node's place in the tree, so candidates keep the tree's order.
    property index = 0
    # Nodes this one's refs name, by the field's name id.
    getter references = {} of Int32 => Array(Node)
    # Nodes whose refs name this one, by the field's name id, for `->`.
    getter referrers = {} of Int32 => Array(Node)
    # False once a rule renews or clears it: its owner no longer holds it.
    property? attached = true
    # The nodes beside it, for a node with no owner: the tree's roots.
    property roots = [] of Node
    @generated : Id?

    def initialize(
      @node_type : NodeType,
      @json : Hash(String, JSON::Any),
      @owner : Node? = nil,
      @attribute : String? = nil,
      @item : Int32? = nil,
    )
      @given_id_key = Names.id(given_id)
      @node_type_id = Names.id(node_type.keyword)
    end

    # Its given ID, by the tree or a rule; "" when its node type declares none.
    def given_id : String
      node_type.given_id(json) || ""
    end

    # Its given ID, or else a generated one.
    def id : Id
      given = given_id
      return Id.new(given) unless given.empty?

      @generated ||= begin
        place = "#{owner.try(&.ref_id)}/#{attribute}"
        item.try { |index| place += "/#{index}" }

        Id.generate(place)
      end
    end

    # `class Order`, `ui-route Order.x23fd9a`.
    def label : String
      "#{node_type.keyword} #{shown_ref_id}"
    end

    # The owners' IDs and this node's own, joined by '.' and escaped, so the
    # ref ID stays unambiguous.
    def ref_id : String
      joined(owner.try(&.ref_id), id.escaped)
    end

    # The ref ID as people read it, each generated ID shortened.
    def shown_ref_id : String
      joined(owner.try(&.shown_ref_id), shown_id)
    end

    # Its ID as people read it: a generated one shortened among its
    # siblings'.
    def shown_id : String
      id.shown(siblings.map(&.id))
    end

    # Whether a ref ID names it, any generated ID in it shortened to a
    # prefix.
    def named?(ref_id : String) : Bool
      return true if ref_id == self.ref_id

      rest, own = Id.split_last(ref_id)
      return false unless id.written?(own)

      if owner = self.owner
        !rest.nil? && owner.named?(rest)
      else
        rest.nil?
      end
    end

    private def joined(owner_id : String?, own : String) : String
      owner_id ? "#{owner_id}.#{own}" : own
    end

    private def siblings : Array(Node)
      owner.try(&.children) || roots
    end

    # The items in an attribute's list, by its key.
    def items(attribute : String) : Array(Node)
      children.select { |child| child.attribute == attribute && child.item }
    end

    # Whether another item of the list it's in holds the given ID `id`;
    # never, outside a list.
    def id_taken?(id : String) : Bool
      owner, attribute = self.owner, self.attribute
      return false unless owner && attribute && item

      owner.items(attribute).any? { |other| other != self && other.given_id == id }
    end

    # The child node an attribute holds, by a sheet's name.
    def child(name : String) : Node?
      key = field_key(name)

      children.find { |child| child.attribute == key && child.item.nil? }
    end

    # Points a ref at `targets`, each of which learns it's pointed at.
    def link(field : String, targets : Array(Node)) : Nil
      id = Names.id(field)
      references[id]?.try &.each { |target| target.referrers[id]?.try(&.delete(self)) }
      references[id] = targets
      targets.each { |target| (target.referrers[id] ||= [] of Node) << self }
    end

    # Writes the generated ID of each node a ref names into its JSON, as an
    # exported ref names it there.
    def write_referenced_ids : Nil
      return unless attached?

      references.each_value do |targets|
        targets.each do |target|
          next unless target.id.generated? && target.attached?

          target.json[target.node_type.id_key] = JSON::Any.new(target.id.text)
        end
      end
    end

    # Nodes a ref names, by a sheet's name.
    def referenced(name : String) : Array(Node)
      references[Names.id(name)]? || [] of Node
    end

    # Nodes whose ref, by a sheet's name, names this one.
    def referring(name : String) : Array(Node)
      referrers[Names.id(name)]? || [] of Node
    end

    # Edits one of the node's fields, by a sheet's name; `none` leaves it
    # out of the tree. A ref edited, by `none` or `empty`, names nothing.
    def edit_field(name : String, value : JSON::Any) : Nil
      key = field_key(name)
      link(key, [] of Node) if node_type.references.has_key?(key)
      if value.raw.nil?
        json.delete(key)
      else
        json[key] = value
      end
      @given_id_key = Names.id(given_id) if key == node_type.id_field
    end

    # A field's value, by a sheet's name; nil when the node has none.
    def field(name : String) : JSON::Any?
      json[field_key(name)]?.try { |value| value unless value.raw.nil? }
    end

    # Whether `name` is the shadow attribute holding the node's parent,
    # named after its node type, unless the node's type declares that name.
    def parent?(name : String) : Bool
      return false if node_type.field(name)

      owner.try(&.node_type_id) == Names.id(name)
    end

    private def field_key(name : String) : String
      node_type.field(name) || Naming.camel(name)
    end

    # What `[field ...]` selectors: the node a reference names, the child
    # nodes an attribute holds, one or a list's items, or the parent, by its
    # node type.
    def related(field : String) : Array(Node)
      id = Names.id(field)
      references[id]?.try { |targets| return targets }

      key = field_key(field)
      held = children.select { |child| child.attribute == key }
      return held unless held.empty?

      owner = self.owner
      return [owner] if owner && parent?(field)

      [] of Node
    end

    def self_and_descendants : Array(Node)
      [self] + children.flat_map(&.self_and_descendants)
    end
  end
end
