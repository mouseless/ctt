module Ctt::Trees
  class Node
    NO_BLOCKS = [] of Position
    NO_CUSTOM = {} of String => JSON::Any

    @numbers : Hash(String, Int32)? = nil
    @counts : Hash(String, {Array(JSON::Any), Hash(JSON::Any, Int32)})? = nil
    @blocks : Array(Position)? = nil
    @custom : Hash(String, JSON::Any)? = nil
    @attachments : Hash(String, Array(Attachment))? = nil
    @tried : Set({String, Attachment})? = nil
    @detached : Set(String)? = nil
    @custom_ranks : Hash(String, Array({Int32, JSON::Any}))? = nil
    @fills : Hash(String, Hash(Attachment, {String, JSON::Any}))? = nil
    @ruled : Set({String, Attachment})? = nil

    getter tree_name : TreeName
    property? removed = false
    property? built = false
    property? halted = false
    property attachment : Attachment? = nil
    property built_rank = -1
    property built_by = -1
    delegate keyword_id, to: node_type

    def blocks : Array(Position)
      @blocks || NO_BLOCKS
    end

    def add_block(position : Position) : Nil
      (@blocks ||= [] of Position) << position
    end

    def custom : Hash(String, JSON::Any)
      @custom || NO_CUSTOM
    end

    def set_custom(name : String, value : JSON::Any, rank : Int32) : Nil
      (@custom ||= {} of String => JSON::Any)[name] = value
      return if rank < 0

      custom_ranks = @custom_ranks ||= {} of String => Array({Int32, JSON::Any})
      (custom_ranks[name] ||= [] of {Int32, JSON::Any}) << {rank, value}
    end

    def custom_before(name : String, rank : Int32?) : JSON::Any?
      return custom[name]? unless rank

      written = @custom_ranks.try(&.[name]?) || return nil
      written.reverse_each.select { |set, _| set < rank }.max_by?(&.[0]).try(&.[1])
    end

    def match_node : Node?
      tree_name.match_node_of(self)
    end

    def tried : Set({String, Attachment})
      @tried ||= Set({String, Attachment}).new
    end

    def tried?(attribute : String, attachment : Attachment) : Bool
      @tried.try(&.includes?({attribute, attachment})) || false
    end

    def attachments(attribute : String) : Array(Attachment)?
      @attachments.try(&.[attribute]?)
    end

    def keys_by_source(attribute : String, & : String -> Bool) : Set(String)
      found = Set(String).new
      attachments = attachments(attribute) || return found
      keys = json[attribute]?.try(&.as_h?).try(&.keys) || return found
      in_order = keys.size == attachments.size
      attachments.each_with_index do |attachment, index|
        source_key = attachment.key || attachment.anchor.id.text
        next unless yield source_key

        found << (in_order ? keys[index] : source_key)
      end

      found
    end

    def attach(
      attribute : String, given : Array(Attachment),
      replace : Bool = false,
    ) : Nil
      @detached.try(&.delete(attribute))
      attachments = @attachments ||= {} of String => Array(Attachment)
      attachments.delete(attribute) if replace
      (attachments[attribute] ||= [] of Attachment).concat(given).uniq!
    end

    def fills(attribute : String) : Hash(Attachment, {String, JSON::Any})
      fills = @fills ||= {} of String => Hash(Attachment, {String, JSON::Any})
      fills[attribute] ||= {} of Attachment => {String, JSON::Any}
    end

    def rule_filled(attribute : String, attachment : Attachment) : Nil
      (@ruled ||= Set({String, Attachment}).new) << {attribute, attachment}
    end

    def rule_filled?(attribute : String, attachment : Attachment) : Bool
      @ruled.try(&.includes?({attribute, attachment})) || false
    end

    def detach(attribute : String) : Nil
      @attachments.try(&.delete(attribute))
      (@detached ||= Set(String).new) << attribute
    end

    def detached?(attribute : String) : Bool
      @detached.try(&.includes?(attribute)) || false
    end

    def items(attribute : String) : Array(Node)
      children.select { |child| child.attribute == attribute && child.item }
    end

    def child(name : String) : Node?
      key = node_type.json_key(name)

      children.find { |child| child.attribute == key && child.item.nil? }
    end

    def next_number(attribute : String) : Int32
      numbers = @numbers ||= {} of String => Int32
      number = numbers[attribute]? || numbered(attribute)
      numbers[attribute] = number + 1

      number
    end

    def keep_numbers(attribute : String) : Nil
      (@numbers ||= {} of String => Int32)[attribute] ||= numbered(attribute)
    end

    def restart_numbers(attribute : String) : Nil
      @numbers.try(&.delete(attribute))
    end

    private def numbered(attribute : String) : Int32
      items(attribute).compact_map(&.item).max?.try(&.+(1)) || Id::FIRST_NUMBER
    end

    def unreference : Nil
      @links.try(&.unreference)
    end

    def write_referenced_ids : Nil
      @links.try(&.write_referenced_ids)
    end

    def referenced(name : String) : Array(Node)
      @links.try(&.referenced(name)) || [] of Node
    end

    def referring(name : String) : Array(Node)
      @links.try(&.referring(name)) || [] of Node
    end

    def crossed_from(name : String) : Array(Node)
      referring = referring(name)
      held = children.select(&.parent?(name))
      return referring if held.empty?

      referring + held
    end

    def crossed_to(name : String) : Array(Node)
      referenced = referenced(name)
      owner = self.owner
      return referenced unless owner && parent?(name)

      referenced + [owner]
    end

    def holds?(name : String, value : JSON::Any) : Bool
      list = name.naming.value_in(json).try(&.as_a?) || return false
      counts = @counts ||= {} of String => {Array(JSON::Any), Hash(JSON::Any, Int32)}
      counted = counts[name]?
      unless counted && counted[0].same?(list)
        counted = {list, list.tally}
        counts[name] = counted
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
      forget_ref_ids
      owner.try(&.children_changed)
    end

    def write_attribute(attribute_key : String, value : JSON::Any?) : Nil
      forget_ref_ids if attribute_key == node_type.id_attribute_key
      return json.delete(attribute_key) && nil if value.nil?

      json[attribute_key] = value
    end

    def give_id(id : String) : Nil
      attribute_key = node_type.id_attribute_key || return
      json[attribute_key] = JSON::Any.new(id)
      @given_id_key = id.naming.id
      forget_ref_ids
      owner.try(&.children_changed)
    end

    def attribute_value(name : String) : JSON::Any?
      json[node_type.json_key(name)]?.try { |value| value unless value.raw.nil? }
    end

    def id_value : JSON::Any?
      id.text.presence.try { |text| JSON::Any.new(text) }
    end

    def hash?(name : String) : Bool
      node_type.attribute_named(name).try(&.collection.hash?) || false
    end

    def parent?(name : String) : Bool
      return false if node_type.attribute_key(name)

      owner = self.owner || return false
      owner.keyword_id == name.naming.id || owner.node_type.named_inline?(name)
    end

    def related(attribute_key : String) : Array(Node)
      id = attribute_key.naming.id
      @links.try(&.references[id]?).try { |targets| return targets }

      key = node_type.json_key(attribute_key)
      held = children.select { |child| child.attribute == key }
      return held unless held.empty?

      owner = self.owner
      return [owner] if owner && parent?(attribute_key)

      [] of Node
    end

    def order_items(attribute : String, ordered : Array(Node)) : Nil
      list = @children || return
      slots = list.each_index.select { |index| list[index].attribute == attribute && list[index].item }.to_a
      return unless slots.size == ordered.size

      slots.each_with_index { |slot, at| list[slot] = ordered[at] }
      children_changed
    end

    def children_changed : Nil
      @shown_ids = nil
      @children_by_key = nil
    end

    def label : String
      "#{node_type.keyword} #{shown_ref_id}"
    end

    def siblings : Array(Node)
      owner = self.owner || return [self]
      name = attribute || return [self]
      return [self] unless item

      owner.items(name).reject(&.removed?)
    end

    def descendants : Array(Node)
      nodes = [] of Node
      each_descendant { |node| nodes << node }

      nodes
    end
  end
end
