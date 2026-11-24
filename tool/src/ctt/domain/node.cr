module Ctt::Domain
  class Node
    getter node_type : NodeType
    getter json : Hash(String, JSON::Any)
    property owner : Node?
    getter attribute : String?
    getter item : Int32?
    getter blocks = [] of Position
    property children = [] of Node
    property? root = false
    getter custom = {} of String => JSON::Any
    @shown_ids : Hash(String, String)? = nil
    @children_by_key : Hash(Int32, Array(Node))? = nil
    getter given_id_key : Int32
    getter node_type_id : Int32
    property index = 0
    getter references = {} of Int32 => Array(Node)
    getter referrers = {} of Int32 => Array(Node)
    property? attached = true
    property? built = false
    property roots = [] of Node
    @generated : Id?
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

        free_id(place)
      end
    end

    private def free_id(place : String) : Id
      taken = owner.try(&.children.map(&.given_id).reject(&.empty?).to_set) || Set(String).new
      generated = Id.generate(place)
      again = 0
      while taken.includes?(generated.text)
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

    def items(attribute : String) : Array(Node)
      children.select { |child| child.attribute == attribute && child.item }
    end

    def child(name : String) : Node?
      key = node_type.field_key(name)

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

    def self.ref_ids(nodes : Enumerable(Node)) : Array(JSON::Any)
      nodes.map { |node| JSON::Any.new(node.ref_id) }
    end

    def unreference : Nil
      referrers.each do |id, referring|
        referring.each do |referrer|
          field = referrer.node_type.references.each_key.find { |key| Names.id(key) == id } || next
          kept = referrer.references[id] - [self]
          referrer.references[id] = kept
          ids = Node.ref_ids(kept)
          if referrer.node_type.collection?(field)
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

    def write_referenced_ids : Nil
      return unless attached?

      write_ref_ids
      references.each_value do |targets|
        targets.each do |target|
          next unless target.id.generated? && target.attached?

          target.json[target.node_type.id_key] = JSON::Any.new(target.id.text)
        end
      end
    end

    private def write_ref_ids : Nil
      node_type.references.each_key do |field|
        targets = references[Names.id(field)]? || next
        next unless json.has_key?(field)

        ids = Node.ref_ids(targets.select(&.attached?))
        json[field] = node_type.collection?(field) ? JSON::Any.new(ids) : ids.first? || next
      end
    end

    def referenced(name : String) : Array(Node)
      references[Names.id(name)]? || [] of Node
    end

    def referring(name : String) : Array(Node)
      referrers[Names.id(name)]? || [] of Node
    end

    def crossed_from(name : String) : Array(Node)
      referring = referring(name)
      held = children.select(&.parent?(name))
      return referring if held.empty?

      referring + held
    end

    @counts = {} of String => {Array(JSON::Any), Hash(JSON::Any, Int32)}

    def holds?(name : String, value : JSON::Any) : Bool
      list = Naming.field(json, name).try(&.as_a?) || return false
      counted = @counts[name]?
      unless counted && counted[0].same?(list)
        counted = {list, list.tally}
        @counts[name] = counted
      end

      counted[1].has_key?(value)
    end

    def edit_field(name : String, value : JSON::Any) : Nil
      key = node_type.field_key(name)
      link(key, [] of Node) if node_type.references.has_key?(key)
      if value.raw.nil?
        json.delete(key)
      else
        json[key] = value
      end

      return unless key == node_type.id_field

      @given_id_key = Names.id(given_id)
      owner.try(&.children_changed)
    end

    def give_id(id : String) : Nil
      field = node_type.id_field || return
      json[field] = JSON::Any.new(id)
      @given_id_key = Names.id(id)
      owner.try(&.children_changed)
    end

    def field(name : String) : JSON::Any?
      json[node_type.field_key(name)]?.try { |value| value unless value.raw.nil? }
    end

    def hash?(name : String) : Bool
      node_type.field(name).try { |field| node_type.hash?(field) } || false
    end

    def parent?(name : String) : Bool
      return false if node_type.field(name)

      owner = self.owner || return false
      owner.node_type_id == Names.id(name) || owner.node_type.named_inline?(name)
    end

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
