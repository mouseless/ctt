module Ctt::Domain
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
    # The blocks that added or renewed it, for a list item a rule gave.
    getter blocks = [] of Position
    getter children = [] of Node
    @shown_ids : Hash(String, String)? = nil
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
    # Whether a rule built it, rather than the tree holding it.
    property? built = false
    # The keys rules gave it, which renewing it keeps.
    getter ruled = Set(String).new
    # The nodes beside it, for a node with no owner: the tree's roots.
    property roots = [] of Node
    @generated : Id?
    # Each list's next item number, past every number given since the list
    # was last emptied, so a removal changes no other item's ID.
    @numbers = {} of String => Int32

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

    # The owners' IDs and this node's own, joined by '/', one holding a '/'
    # in backticks, so the ref ID stays unambiguous.
    def ref_id : String
      joined(owner.try(&.ref_id), id.quoted)
    end

    # The ref ID as people read it, each generated ID shortened.
    def shown_ref_id : String
      joined(owner.try(&.shown_ref_id), shown_id)
    end

    # Its ID as people read it: a generated one shortened among its
    # siblings'.
    def shown_id : String
      return id.quoted unless id.generated?

      owner = self.owner
      return id.shown(roots.map(&.id)) unless owner

      owner.shown_ids[id.text]
    end

    # Its children's generated IDs, each shortened among the others', worked
    # out once until its children change.
    protected def shown_ids : Hash(String, String)
      @shown_ids ||= Id.shortest(children.map(&.id))
    end

    # Its children changed: their short IDs are worked out again when asked.
    def children_changed : Nil
      @shown_ids = nil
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
      owner_id ? "#{owner_id}#{Id::SEPARATOR}#{own}" : own
    end

    private def siblings : Array(Node)
      owner.try(&.children) || roots
    end

    # The items in an attribute's list, by its key.
    def items(attribute : String) : Array(Node)
      children.select { |child| child.attribute == attribute && child.item }
    end

    # The child node an attribute holds, by a sheet's name.
    def child(name : String) : Node?
      key = field_key(name)

      children.find { |child| child.attribute == key && child.item.nil? }
    end

    # The number the next item added to a list takes.
    def next_number(attribute : String) : Int32
      number = @numbers[attribute]? || numbered(attribute)
      @numbers[attribute] = number + 1

      number
    end

    # Before an item leaves the list, so its number isn't given again.
    def keep_numbers(attribute : String) : Nil
      @numbers[attribute] ||= numbered(attribute)
    end

    # Once the list is emptied, numbers start again from 0.
    def restart_numbers(attribute : String) : Nil
      @numbers.delete(attribute)
    end

    private def numbered(attribute : String) : Int32
      items(attribute).compact_map(&.item).max?.try(&.+(1)) || 0
    end

    # Drops the node, taken out of the tree, from every ref naming it, its
    # ref ID too, as a ref naming no node is dropped.
    def unreference : Nil
      referrers.each do |id, referring|
        referring.each do |referrer|
          field = referrer.node_type.references.each_key.find { |key| Names.id(key) == id } || next
          kept = referrer.references[id] - [self]
          referrer.references[id] = kept
          ids = kept.map { |target| JSON::Any.new(target.ref_id) }
          if referrer.node_type.items.has_key?(field)
            referrer.json[field] = JSON::Any.new(ids)
          else
            referrer.json.delete(field)
          end
        end
      end
      referrers.clear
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

    # Each list's count per value, by a sheet's name, with the list it
    # counts: a write gives the attribute a new list, so a count whose list
    # is gone is counted again.
    @counts = {} of String => {UInt64, Hash(JSON::Any, Int32)}

    # Whether a list holds `value`, `[tags~="sale"]`, looked up in its
    # counts instead of walking its items.
    def holds?(name : String, value : JSON::Any) : Bool
      list = Naming.field(json, name).try(&.as_a?) || return false
      counted = @counts[name]?
      unless counted && counted[0] == list.object_id
        counted = {list.object_id, list.tally}
        @counts[name] = counted
      end

      counted[1].has_key?(value)
    end

    # Edits one of the node's fields, by a sheet's name; `none` leaves it
    # out of the tree. A ref edited, by `none` or `empty`, names nothing.
    def edit_field(name : String, value : JSON::Any) : Nil
      key = field_key(name)
      ruled << key
      link(key, [] of Node) if node_type.references.has_key?(key)
      if value.raw.nil?
        json.delete(key)
      else
        json[key] = value
      end
      @given_id_key = Names.id(given_id) if key == node_type.id_field
    end

    # Its ID, from a key a rule gives it as it builds or renews the node.
    def give_id(id : String) : Nil
      field = node_type.id_field || return
      json[field] = JSON::Any.new(id)
      @given_id_key = Names.id(id)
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
