module Ctt::Trees
  record Refs, nodes : Array(Node) do
    def ids : Array(Trees::Value)
      nodes.map { |node| Trees::Value.new(node.ref_id) }
    end
  end

  class Node
    NO_NODES = [] of Node

    def self.held_form(attribute : Attributes::Attribute, value : Trees::Value) : NodeValue
      return value if attribute.collection.single? || !attribute.holds_values?

      Items.of(value) || value
    end

    @shown_ids : Hash(UInt64, String)? = nil
    @children_by_key : Hash(Int32, Array(Node))? = nil
    @generated : Id?
    @ref_id : String? = nil
    @links : CrossLinks::Links? = nil
    @children : Array(Node)? = nil
    @top : Node? = nil

    @@written = Hash(Int32, Int32).new(0)
    @@watched = {} of Int32 => Array(Node)

    def self.written(name_id : Int32) : Int32
      @@written[name_id]
    end

    def self.watch(name_id : Int32) : Array(Node)
      @@watched[name_id] ||= [] of Node
    end

    getter node_type : Schemas::NodeType
    getter tree_name : TreeName
    getter values : NodeValues
    property owner : Node?
    getter attribute : String?
    getter item : Int32?
    property? root = false
    getter given_id_key : Int32
    property index = 0
    property place = 0
    property roles_given : Set(String)? = nil
    setter top : Node?
    getter alone : Array(Node) { [self] of Node }

    def initialize(
      @node_type : Schemas::NodeType, @values : NodeValues, @tree_name : TreeName,
      @owner : Node? = nil,
      @attribute : String? = nil,
      @item : Int32? = nil,
    )
      @given_id_key = given_id.naming.id
    end

    def children : Array(Node)
      @children ||= begin
        held = [] of Node
        node_type.child_keys.each { |attribute_key| held.concat(children_of(attribute_key)) }
        held.each_with_index { |child, at| child.place = at }

        held
      end
    end

    def roots : Array(Node)
      @top.try(&.children) || NO_NODES
    end

    def []?(attribute_key : String) : Trees::Value?
      shown(attribute_key, values[attribute_key]?)
    end

    private def shown(attribute_key : String, held : NodeValue?) : Trees::Value?
      case held
      when Trees::Value then held
      when Refs         then ref_ids(attribute_key, held)
      when Items        then listed(attribute_key, held)
      end
    end

    private def listed(attribute_key : String, items : Items) : Trees::Value?
      attribute = node_type.attribute(attribute_key)
      return nil unless attribute.try(&.attaches_values?)

      items.value(attribute.try(&.collection.hash?) || false)
    end

    private def ref_ids(attribute_key : String, refs : Refs) : Trees::Value?
      ids = refs.ids
      return ids.first? if node_type.single?(attribute_key)

      Trees::Value.new(ids)
    end

    def []=(attribute_key : String, value : Trees::Value) : Trees::Value
      unlink(attribute_key)
      written(attribute_key)
      values[attribute_key] = held_form(attribute_key, value)

      value
    end

    def held_form(attribute_key : String, value : Trees::Value) : NodeValue
      node_type.attribute(attribute_key).try { |attribute| Node.held_form(attribute, value) } || value
    end

    def []=(attribute_key : String, raw : Trees::Value::Type) : Trees::Value
      self[attribute_key] = Trees::Value.new(raw)
    end

    def delete(attribute_key : String) : Nil
      unlink(attribute_key)
      written(attribute_key)
      held = values.delete(attribute_key)
      children_changed if held.is_a?(Node | Items)
    end

    def keep_values(kept : String?) : Nil
      values.each_key { |attribute_key| written(attribute_key) unless attribute_key == kept }
      values.keep(kept)
    end

    private def written(attribute_key : String) : Nil
      id = attribute_key.naming.id
      @@written[id] += 1
      @@watched[id]?.try(&.<< self)
    end

    def refs(attribute_key : String) : Array(Node)
      values[attribute_key]?.as?(Refs).try(&.nodes) || NO_NODES
    end

    def link(attribute_key : String, targets : Array(Node)) : Nil
      unlink(attribute_key)
      values[attribute_key] = Refs.new(targets)
      id = attribute_key.naming.id
      targets.each { |target| (target.links.referrers[id] ||= [] of Node) << self }
    end

    def add_link(attribute_key : String, target : Node) : Nil
      held = values[attribute_key]?.as?(Refs)
      held ? held.nodes << target : (values[attribute_key] = Refs.new([target]))
      (target.links.referrers[attribute_key.naming.id] ||= [] of Node) << self
    end

    def remove_link(attribute_key : String, target : Node) : Nil
      held = values[attribute_key]?.as?(Refs) || return
      held.nodes.delete(target)
      target.links.referrers[attribute_key.naming.id]?.try(&.delete(self))
      values.delete(attribute_key) if held.nodes.empty? && node_type.single?(attribute_key)
    end

    def unlink_all : Nil
      values.each_key { |attribute_key| unlink(attribute_key) }
    end

    def give_role(attribute_key : String) : Nil
      (@roles_given ||= Set(String).new) << attribute_key
    end

    def role_given?(attribute_key : String) : Bool
      @roles_given.try(&.includes?(attribute_key)) || false
    end

    def forget_role(attribute_key : String) : Nil
      @roles_given.try(&.delete(attribute_key))
    end

    private def unlink(attribute_key : String) : Nil
      held = values[attribute_key]?.as?(Refs) || return
      id = attribute_key.naming.id
      held.nodes.each { |target| target.links.referrers[id]?.try(&.delete(self)) }
    end

    def items(attribute_key : String) : Array(Node)
      values[attribute_key]?.as?(Items).try(&.nodes) || NO_NODES
    end

    def held(attribute_key : String) : Array(Item)
      values[attribute_key]?.as?(Items | Trees::Value).try(&.as_items) || [] of Item
    end

    def held_child(attribute_key : String) : Node?
      values[attribute_key]?.as?(Node)
    end

    def children_of(attribute_key : String) : Array(Node)
      case held = values[attribute_key]?
      when Items then held.nodes
      when Node  then held.alone
      else            NO_NODES
      end
    end

    def hold_items(attribute_key : String) : Items
      held = values[attribute_key]?.as?(Items)
      return held if held

      values[attribute_key] = Items.new
    end

    def add_child(child : Node) : Nil
      attribute_key = child.attribute.not_nil!
      unless child.item
        written(attribute_key)
        values[attribute_key] = child

        return children_changed
      end

      hold_items(attribute_key) << child
      by_key = @children_by_key
      children_changed
      @children_by_key = by_key if by_key && keyed_last?(by_key, child)
    end

    private def keyed_last?(by_key : Hash(Int32, Array(Node)), child : Node) : Bool
      keyed = by_key[child.given_id_key] ||= [] of Node
      return false unless keyed.empty? || keyed.last.attribute == child.attribute

      keyed << child
      true
    end

    def children_changed : Nil
      @children = nil
      @shown_ids = nil
      @children_by_key = nil
    end

    def given_id : String
      attribute_key = node_type.id_attribute_key || return ""

      values[attribute_key]?.as?(Trees::Value).try(&.as_s?) || ""
    end

    def key_text : String?
      id.text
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

    def shown : String
      return Sheets::Naming::ROOT if root?

      "#{node_type.keyword} '#{shown_ref_id}'"
    end

    def shown_id : String
      return id.quoted unless id.generated?

      (owner || @top).try(&.shown_ids[object_id]?) || id.text
    end

    protected def shown_ids : Hash(UInt64, String)
      @shown_ids ||= begin
        shortest = Id.shortest(children.map(&.id))
        children.each_with_object({} of UInt64 => String) do |child, shown|
          shortest[child.id.text]?.try { |text| shown[child.object_id] = text }
        end
      end
    end

    def children_keyed(key : Int32) : Array(Node)
      (@children_by_key ||= children.group_by(&.given_id_key))[key]? || [] of Node
    end

    def links : CrossLinks::Links
      @links ||= CrossLinks::Links.new(self)
    end

    def links? : CrossLinks::Links?
      @links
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
