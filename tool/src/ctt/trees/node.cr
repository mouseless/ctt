module Ctt::Trees
  class Node
    def self.ref_ids(nodes : Enumerable(Node)) : Array(JSON::Any)
      nodes.map { |node| JSON::Any.new(node.ref_id) }
    end

    @shown_ids : Hash(String, String)? = nil
    @children_by_key : Hash(Int32, Array(Node))? = nil
    @generated : Id?
    @numbers = {} of String => Int32
    @counts = {} of String => {Array(JSON::Any), Hash(JSON::Any, Int32)}
    @attachments : Hash(String, Array(Node))? = nil

    getter node_type : Schemas::NodeType
    getter json : Hash(String, JSON::Any)
    getter tree_name : TreeName
    property owner : Node?
    getter attribute : String?
    getter item : Int32?
    getter blocks = [] of Position
    property children = [] of Node
    property? root = false
    getter custom = {} of String => JSON::Any
    getter given_id_key : Int32
    getter node_type_id : Int32
    property index = 0
    getter references = {} of Int32 => Array(Node)
    getter referrers = {} of Int32 => Array(Node)
    property? removed = false
    property? built = false
    property roots = [] of Node
    property attached_source : Node? = nil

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

    def label : String
      "#{node_type.keyword} #{shown_ref_id}"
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

    def children_changed : Nil
      @shown_ids = nil
      @children_by_key = nil
    end

    def children_keyed(key : Int32) : Array(Node)
      (@children_by_key ||= children.group_by(&.given_id_key))[key]? || [] of Node
    end

    def named?(ref_id : String) : Bool
      return true if ref_id == self.ref_id

      rest, own = Id.split_last(ref_id)
      return false unless id.written?(own)

      owner = self.owner
      return rest.nil? if owner.nil? || owner.root?

      !rest.nil? && owner.named?(rest)
    end

    private def joined(owner_id : String?, own : String) : String
      owner_id.presence ? "#{owner_id}#{Id::SEPARATOR}#{own}" : own
    end

    def match_node : Node?
      tree_name.match_node_of(self)
    end

    def attachments(attribute : String) : Array(Node)?
      @attachments.try(&.[attribute]?)
    end

    def attach(attribute : String, sources : Array(Node)) : Nil
      held = (@attachments ||= {} of String => Array(Node))[attribute] ||= [] of Node
      held.concat(sources).uniq!
    end

    def items(attribute : String) : Array(Node)
      children.select { |child| child.attribute == attribute && child.item }
    end

    def child(name : String) : Node?
      key = node_type.json_key(name)

      children.find { |child| child.attribute == key && child.item.nil? }
    end

    def next_number(attribute : String) : Int32
      number = @numbers[attribute]? || numbered(attribute)
      @numbers[attribute] = number + 1

      number
    end

    def keep_numbers(attribute : String) : Nil
      @numbers[attribute] ||= numbered(attribute)
    end

    def restart_numbers(attribute : String) : Nil
      @numbers.delete(attribute)
    end

    private def numbered(attribute : String) : Int32
      items(attribute).compact_map(&.item).max?.try(&.+(1)) || 0
    end

    def unreference : Nil
      referrers.each do |id, referring|
        referring.each do |referrer|
          attribute = referrer.node_type.attributes.each_value.find do |held|
            held.attribute_type.ref? && held.key.naming.id == id
          end
          attribute_key = attribute.try(&.key) || next
          kept = referrer.references[id] - [self]
          referrer.references[id] = kept
          ids = Node.ref_ids(kept)
          if attribute.try { |found| !found.collection.single? }
            referrer.json[attribute_key] = JSON::Any.new(ids)
          else
            referrer.json.delete(attribute_key)
          end
        end
      end

      referrers.clear
    end

    def link(attribute_key : String, targets : Array(Node)) : Nil
      id = attribute_key.naming.id
      references[id]?.try &.each { |target| target.referrers[id]?.try(&.delete(self)) }
      references[id] = targets
      targets.each { |target| (target.referrers[id] ||= [] of Node) << self }
    end

    def write_referenced_ids : Nil
      return if removed?

      write_ref_ids
      references.each_value do |targets|
        targets.each do |target|
          next unless target.id.generated? && !target.removed?

          target.json[target.node_type.id_key] = JSON::Any.new(target.id.text)
        end
      end
    end

    private def write_ref_ids : Nil
      node_type.attributes.each_value do |attribute|
        next unless attribute.attribute_type.ref?

        attribute_key = attribute.key
        targets = references[attribute_key.naming.id]? || next
        next unless json.has_key?(attribute_key)

        ids = Node.ref_ids(targets.reject(&.removed?))
        json[attribute_key] = attribute.collection.single? ? ids.first? || next : JSON::Any.new(ids)
      end
    end

    def referenced(name : String) : Array(Node)
      references[name.naming.id]? || [] of Node
    end

    def referring(name : String) : Array(Node)
      referrers[name.naming.id]? || [] of Node
    end

    def crossed_from(name : String) : Array(Node)
      referring = referring(name)
      held = children.select(&.parent?(name))
      return referring if held.empty?

      referring + held
    end

    def holds?(name : String, value : JSON::Any) : Bool
      list = name.naming.value_in(json).try(&.as_a?) || return false
      counted = @counts[name]?
      unless counted && counted[0].same?(list)
        counted = {list, list.tally}
        @counts[name] = counted
      end

      counted[1].has_key?(value)
    end

    def edit_attribute(name : String, value : JSON::Any) : Nil
      key = node_type.json_key(name)
      link(key, [] of Node) if node_type.attribute(key).try(&.attribute_type.ref?)
      if value.raw.nil?
        json.delete(key)
      else
        json[key] = value
      end

      return unless key == node_type.id_attribute_key

      @given_id_key = given_id.naming.id
      owner.try(&.children_changed)
    end

    def give_id(id : String) : Nil
      attribute_key = node_type.id_attribute_key || return
      json[attribute_key] = JSON::Any.new(id)
      @given_id_key = id.naming.id
      owner.try(&.children_changed)
    end

    def attribute_value(name : String) : JSON::Any?
      json[node_type.json_key(name)]?.try { |value| value unless value.raw.nil? }
    end

    def hash?(name : String) : Bool
      node_type.attribute_named(name).try(&.collection.hash?) || false
    end

    def parent?(name : String) : Bool
      return false if node_type.attribute_key(name)

      owner = self.owner || return false
      owner.node_type_id == name.naming.id || owner.node_type.named_inline?(name)
    end

    def related(attribute_key : String) : Array(Node)
      id = attribute_key.naming.id
      references[id]?.try { |targets| return targets }

      key = node_type.json_key(attribute_key)
      held = children.select { |child| child.attribute == key }
      return held unless held.empty?

      owner = self.owner
      return [owner] if owner && parent?(attribute_key)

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
