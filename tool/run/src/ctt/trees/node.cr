module Ctt::Trees
  class Node
    NO_BLOCKS = [] of Position
    NO_CUSTOM = {} of String => Trees::Value

    @numbers : Hash(String, Int32)? = nil
    @blocks : Array(Position)? = nil
    @custom : Hash(String, Trees::Value)? = nil
    @attachments : Hash(String, Array(Attachment))? = nil
    @tried : Set({String, Attachment})? = nil
    @detached : Set(String)? = nil
    @custom_ranks : Hash(String, Array({Int32, Trees::Value}))? = nil
    @custom_texts : Set(String)? = nil
    @fills : Hash(String, Hash(Attachment, {String, Trees::Value}))? = nil
    @loaded_entries : Hash(String, Array({String, Trees::Value}))? = nil
    @ruled : Set({String, Attachment})? = nil
    @slots : Hash(String, Int32)? = nil

    property attachment : Attachment? = nil
    property? removed = false
    property? built = false
    property? halted = false
    property built_rank = -1
    property built_by = -1
    delegate keyword_id, to: node_type

    def given : Value | Node
      self
    end

    def text : String?
    end

    def whole : Int64?
    end

    def shown_type : String
      node_type.keyword.naming.article
    end

    def written : String
      shown_type
    end

    def slot(attribute_key : String) : Int32?
      @slots.try(&.[attribute_key]?)
    end

    def take_slot(attribute_key : String, slot : Int32) : Nil
      (@slots ||= {} of String => Int32)[attribute_key] = slot
    end

    def free_slot(attribute_key : String) : Nil
      @slots.try(&.delete(attribute_key))
    end

    def blocks : Array(Position)
      @blocks || NO_BLOCKS
    end

    def add_block(position : Position) : Nil
      (@blocks ||= [] of Position) << position
    end

    def custom : Hash(String, Trees::Value)
      @custom || NO_CUSTOM
    end

    def set_custom(name : String, value : Trees::Value, rank : Int32, text : Bool = false) : Nil
      (@custom ||= {} of String => Trees::Value)[name] = value
      if text
        (@custom_texts ||= Set(String).new) << name
      else
        @custom_texts.try(&.delete(name))
      end
      return if rank < 0

      custom_ranks = @custom_ranks ||= {} of String => Array({Int32, Trees::Value})
      (custom_ranks[name] ||= [] of {Int32, Trees::Value}) << {rank, value}
    end

    def custom_text?(name : String) : Bool
      @custom_texts.try(&.includes?(name)) || false
    end

    def custom_before(name : String, rank : Int32?) : Trees::Value?
      return custom[name]? unless rank

      latest = nil
      @custom_ranks.try(&.[name]?).try &.each do |given|
        latest = given if given[0] < rank && (latest.nil? || given[0] >= latest[0])
      end

      latest.try(&.[1])
    end

    def keyed_by?(id : Selectors::IdSelector) : Bool
      key_text.try { |found| id.key?(found) } || false
    end

    def ranked_among : Node?
      nil
    end

    def placed_by?(position : Selectors::PositionSelector, ranked : Set(UInt64), at : Int32, size : Int32) : Bool
      position.at?(at, size)
    end

    def picked_by?(compound : Syntax::Compound, place : {Int32, Int32}, holder : Node? = nil) : Bool
      compound.matches?(self)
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

    def attached_as(owner : Node, attribute_key : String, at : Int32) : Attachment
      Attachment.new(self)
    end

    def held_attachments(attribute_key : String) : Array(Attachment)
      held(attribute_key).map_with_index { |item, at| item.attached_as(self, attribute_key, at) }
    end

    def positions(name : String) : Array(Attachment)
      attribute_key = node_type.value_key(name)
      attachments(attribute_key).try { |attached| return attached }
      return related(name).map { |node| Attachment.new(node) } if held(attribute_key).empty?

      held_attachments(attribute_key)
    end

    def keys_by_source(attribute : String, & : String -> Bool) : Set(String)
      found = Set(String).new
      attachments = attachments(attribute) || return found
      keys = held(attribute).compact_map(&.key_text)
      in_order = keys.size == attachments.size
      attachments.each_with_index do |attachment, index|
        source_key = attachment.entry_key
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

    def loaded_entries(attribute : String) : Array({String, Trees::Value})
      loaded = @loaded_entries ||= {} of String => Array({String, Trees::Value})
      loaded[attribute] ||= held(attribute).compact_map do |item|
        item.as?(Entry).try { |entry| {entry.key.to_s, entry.value} unless entry.attachment }
      end
    end

    def fills(attribute : String) : Hash(Attachment, {String, Trees::Value})
      fills = @fills ||= {} of String => Hash(Attachment, {String, Trees::Value})
      fills[attribute] ||= {} of Attachment => {String, Trees::Value}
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

    def holds_one?(attribute : String) : Bool
      tree_name.is_a?(TreeName::Target) && auto_gives_one?(attribute)
    end

    def auto_gives_one?(attribute : String) : Bool
      return false if attachments(attribute) || detached?(attribute)

      node_type.attribute(attribute).try(&.shape).try(&.holds_one?) || false
    end

    def child(name : String) : Node?
      held_child(node_type.value_key(name))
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
      return if removed?

      values.each_value do |held|
        next unless held.is_a?(Refs)

        held.nodes.each do |target|
          target.write_attribute(target.node_type.id_key, target.id.text) if target.id.generated? && !target.removed?
        end
      end
    end

    def referenced(name : String) : Array(Node)
      refs(node_type.value_key(name))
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

    def holds?(name : String, value : Trees::Value) : Bool
      attribute = node_type.attribute_named(name) || return false
      items = values[attribute.key]?.as?(Items) || return false

      !attribute.collection.hash? && items.holds?(value)
    end

    def edit_attribute(name : String, value : Trees::Value) : Nil
      key = node_type.value_key(name)
      forget_role(key)
      if value.none?
        delete(key)
      else
        self[key] = value
      end
    end

    def write_attribute(attribute_key : String, raw : Trees::Value::Type) : Nil
      write_attribute(attribute_key, Trees::Value.new(raw))
    end

    def write_attribute(attribute_key : String, value : Trees::Value?) : Nil
      forget_ref_ids if attribute_key == node_type.id_attribute_key
      return delete(attribute_key) unless value

      self[attribute_key] = value
    end

    def give_id(id : String) : Nil
      attribute_key = node_type.id_attribute_key || return
      self[attribute_key] = id
      @given_id_key = id.naming.id
      forget_ref_ids
      (owner || @top).try(&.children_changed)
    end

    def attribute_value(name : String) : Trees::Value?
      self[node_type.value_key(name)]?.try { |value| value unless value.none? }
    end

    def has_attribute?(name : String) : Bool
      key = node_type.value_key(name)
      return values.has_key?(key) if node_type.attribute(key).try(&.holds_nodes?)

      !attribute_value(name).nil?
    end

    def id_value : Trees::Value?
      id.text.presence.try { |text| Trees::Value.new(text) }
    end

    def empty_hash_falsy?(name : String) : Bool
      attribute = node_type.attribute_named(name) || return false

      attribute.collection.hash?
    end

    def parent?(name : String) : Bool
      return false if node_type.attribute_key(name)

      owner = self.owner || return false
      owner.keyword_id == name.naming.id || owner.node_type.named_inline?(name)
    end

    def related(attribute_key : String) : Array(Node)
      case held = values[node_type.value_key(attribute_key)]?
      when Refs  then return held.nodes
      when Items then return held.nodes unless held.nodes.empty?
      when Node  then return held.alone
      end

      owner = self.owner
      return owner.alone if owner && parent?(attribute_key)

      [] of Node
    end

    def order_items(attribute_key : String, ordered : Array(Node)) : Nil
      held = values[attribute_key]?.as?(Items) || return
      return unless held.nodes.size == ordered.size

      reindexed(held) { held.order(ordered) }
    end

    def in_attachment_order : Nil
      @attachments.try &.each { |attribute_key, attachments| in_attachment_order(attribute_key, attachments) }
    end

    private def in_attachment_order(attribute_key : String, attachments : Array(Attachment)) : Nil
      held = values[attribute_key]?.as?(Items).try(&.all) || return
      rank = attachments.each_with_index.to_h { |attachment, index| {attachment, index} }
      slots = held.each_index.select { |index| held[index].attachment.try { |on| rank.has_key?(on) } }.to_a
      return if slots.size < 2

      sorted = slots.map { |index| held[index] }.sort_by! { |item| rank[item.attachment.not_nil!] }
      ordered = held.dup
      slots.each_with_index { |slot, at| ordered[slot] = sorted[at] }
      order_all_items(attribute_key, ordered)
    end

    def order_all_items(attribute_key : String, ordered : Array(Item)) : Nil
      held = values[attribute_key]?.as?(Items) || return
      return unless held.all.size == ordered.size

      reindexed(held) { held.order_all(ordered) }
    end

    private def reindexed(held : Items, &) : Nil
      places = held.nodes.flat_map(&.self_and_descendants).map(&.index).sort!
      yield
      held.nodes.flat_map(&.self_and_descendants).each_with_index { |node, at| node.index = places[at] }

      children_changed
    end

    def remove_children(attribute_key : String, taken : Array(Node)) : Nil
      case held = values[attribute_key]?
      when Node
        values.delete(attribute_key) if taken.any?(&.same?(held))
      when Items
        held.remove(taken.to_set(&.object_id))
      end
      children_changed
    end

    def copy(owner : Node?, copies : Hash(UInt64, Node)) : Node
      copied = values.each_with_object(NodeValues.new(node_type)) do |(attribute_key, held), kept|
        kept[attribute_key] = case held
                              when Trees::Value then held.clone
                              when Refs         then held
                              else                   Items.new
                              end
      end
      node = Node.new(node_type, copied, tree_name, owner, attribute, item)
      node.roles_given = roles_given.dup
      copies[object_id] = node
      below = node unless root?
      values.each do |attribute_key, held|
        case held
        when Node  then copied[attribute_key] = held.copy(below, copies)
        when Items then copied[attribute_key] = held.copy(&.copy(below, copies))
        end
      end
      node.children_changed

      node
    end

    def copy_refs(copies : Hash(UInt64, Node)) : Nil
      values.map! do |held|
        held.is_a?(Refs) ? Refs.new(held.nodes.compact_map { |target| copies[target.object_id]? }) : held
      end
    end

    def self.in_order(nodes : Array(Node)) : Array(Node)
      return nodes if (1...nodes.size).all? { |at| nodes[at - 1].order(nodes[at]) < 0 }

      nodes.uniq!.sort! { |left, right| left.order(right) }
    end

    def order(other : Node) : Int32
      return 0 if same?(other)

      deeper = depth - other.depth
      left = above(deeper)
      right = other.above(-deeper)
      return deeper.sign if left.same?(right)

      until (owner = left.owner).same?(right.owner)
        left, right = left.owner.not_nil!, right.owner.not_nil!
      end

      left.placed(owner) <=> right.placed(owner)
    end

    protected def depth : Int32
      depth = 0
      node = self
      while node = node.owner
        depth += 1
      end

      depth
    end

    protected def above(levels : Int32) : Node
      levels.times.reduce(self) { |node, _| node.owner.not_nil! }
    end

    protected def placed(owner : Node?) : Int32
      return index if owner.nil? || removed?

      owner.children
      place
    end

    def value_named(name : String) : Trees::Value?
      self[node_type.value_key(name)]?
    end

    def label : String
      "#{node_type.keyword} #{shown_ref_id}"
    end

    def item_place : {Int32, Int32}?
      held = owner.try { |found| attribute.try { |name| found.values[name]?.as?(Items) } }
      return {0, 1} unless held && item

      held.place_of(self)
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
