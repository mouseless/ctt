module Ctt::Domain
  # Edits change the node's own JSON object, which is what the tree exports.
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

    def given_id : String
      node_type.given_id(json) || ""
    end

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

    # An ID holding a '/' goes in backticks, so the ref ID stays unambiguous.
    def ref_id : String
      joined(owner.try(&.ref_id), id.quoted)
    end

    def shown_ref_id : String
      joined(owner.try(&.shown_ref_id), shown_id)
    end

    # A generated ID shortened among its siblings'.
    def shown_id : String
      return id.quoted unless id.generated?

      owner = self.owner
      return Id.shortest(roots.map(&.id))[id.text] unless owner

      owner.shown_ids[id.text]
    end

    protected def shown_ids : Hash(String, String)
      @shown_ids ||= Id.shortest(children.map(&.id))
    end

    def children_changed : Nil
      @shown_ids = nil
    end

    # Any generated ID in the ref ID may be shortened to a prefix.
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

    # The items in an attribute's list, by its key.
    def items(attribute : String) : Array(Node)
      children.select { |child| child.attribute == attribute && child.item }
    end

    # The child node an attribute holds, by a sheet's name.
    def child(name : String) : Node?
      key = node_type.field_key(name)

      children.find { |child| child.attribute == key && child.item.nil? }
    end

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

    # The nodes' ref IDs, as a ref holds them.
    def self.ref_ids(nodes : Enumerable(Node)) : Array(JSON::Any)
      nodes.map { |node| JSON::Any.new(node.ref_id) }
    end

    # Drops the node, taken out of the tree, from every ref naming it, its
    # ref ID too, as a ref naming no node is dropped.
    def unreference : Nil
      referrers.each do |id, referring|
        referring.each do |referrer|
          field = referrer.node_type.references.each_key.find { |key| Names.id(key) == id } || next
          kept = referrer.references[id] - [self]
          referrer.references[id] = kept
          ids = Node.ref_ids(kept)
          if referrer.node_type.items.has_key?(field)
            referrer.json[field] = JSON::Any.new(ids)
          else
            referrer.json.delete(field)
          end
        end
      end

      referrers.clear
    end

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

    # What `x::name -> node` crosses from: the nodes whose ref `name` points
    # at this one, and its children, whose parent `name` names.
    def crossed_from(name : String) : Array(Node)
      referring = referring(name)
      held = children.select(&.parent?(name))
      return referring if held.empty?

      referring + held
    end

    # Each list's count per value, by a sheet's name, with the list it
    # counts: a write gives the attribute a new list, so a count whose list
    # is gone is counted again. It holds the list itself, not its address,
    # which a new list could reuse once the old one is collected.
    @counts = {} of String => {Array(JSON::Any), Hash(JSON::Any, Int32)}

    # Whether a list holds `value`, `[tags~="sale"]`, looked up in its
    # counts instead of walking its items.
    def holds?(name : String, value : JSON::Any) : Bool
      list = Naming.field(json, name).try(&.as_a?) || return false
      counted = @counts[name]?
      unless counted && counted[0].same?(list)
        counted = {list, list.tally}
        @counts[name] = counted
      end

      counted[1].has_key?(value)
    end

    # Edits one of the node's fields, by a sheet's name; `none` leaves it
    # out of the tree. A ref edited, by `none` or `empty`, names nothing.
    def edit_field(name : String, value : JSON::Any) : Nil
      key = node_type.field_key(name)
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
      json[node_type.field_key(name)]?.try { |value| value unless value.raw.nil? }
    end

    # Whether a field, by a sheet's name, is a hash.
    def hash?(name : String) : Bool
      node_type.field(name).try { |field| node_type.hash?(field) } || false
    end

    # Whether `name` is the shadow attribute holding the node's parent,
    # named after its node type, unless the node's type declares that name.
    def parent?(name : String) : Bool
      return false if node_type.field(name)

      owner.try(&.node_type_id) == Names.id(name)
    end

    # What `[field ...]` selects: the node a reference names, the child
    # nodes an attribute holds, one or a list's items, or the parent, by its
    # node type.
    def related(field : String) : Array(Node)
      id = Names.id(field)
      references[id]?.try { |targets| return targets }

      key = node_type.field_key(field)
      held = children.select { |child| child.attribute == key }
      return held unless held.empty?

      owner = self.owner
      return [owner] if owner && parent?(field)

      [] of Node
    end

    def self_and_descendants : Array(Node)
      nodes = [self]
      each_descendant { |node| nodes << node }

      nodes
    end

    def descendants : Array(Node)
      nodes = [] of Node
      each_descendant { |node| nodes << node }

      nodes
    end

    # Every node below, in tree order. A stack, not recursion: a method
    # that yields can't call itself, and a tree may be dump-sized.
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
