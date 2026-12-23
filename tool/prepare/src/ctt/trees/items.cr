module Ctt::Trees
  class Entry
    getter value : Value
    getter key : String?
    getter place : Int32?
    getter part : Int32

    def_equals_and_hash value, key, place, part

    def initialize(@value : Value, @key : String? = nil, @place : Int32? = nil, @part : Int32 = 0)
    end

    def with(value : Value, key : String? = self.key) : Entry
      Entry.new(value, key, place, part)
    end

    def key_text : String?
      key
    end
  end

  alias Item = Node | Entry

  class Items
    @kept = 0
    @nodes : Array(Node)? = nil
    @places : Hash(UInt64, Int32)? = nil
    @tally : Set(Value)? = nil
    @named : Hash(Int32, Array(Int32))? = nil
    @written : Hash(String, Array(Int32))? = nil

    getter all : Array(Item)

    def self.of(nodes : Array(Node)) : Items
      new(nodes.map(&.as(Item)))
    end

    def self.of(value : Value) : Items?
      value.as_h?.try { |hash| return new(hash.map { |key, held| Entry.new(held, key).as(Item) }, value) }

      value.as_a?.try { |list| new(list.map { |held| Entry.new(held).as(Item) }, value) }
    end

    def initialize(@all : Array(Item) = [] of Item, @value : Value? = nil)
    end

    def value(hash : Bool) : Value
      @value ||= if hash
                   Value.new(@all.compact_map(&.as?(Entry)).to_h { |entry| {entry.key.to_s, entry.value} })
                 else
                   Value.new(@all.compact_map { |item| item.as?(Entry).try(&.value) })
                 end
    end

    def as_items : Array(Item)
      @all
    end

    def holds?(value : Value) : Bool
      (@tally ||= @all.compact_map { |item| item.as?(Entry).try(&.value) }.to_set).includes?(value)
    end

    def nodes : Array(Node)
      @nodes ||= @all.compact_map(&.as?(Node))
    end

    def empty? : Bool
      @all.empty?
    end

    def <<(item : Item) : self
      @all << item
      changed
    end

    def keyed_at(key : String) : Array(Int32)
      (@written ||= keys_at { |text| text })[key]? || [] of Int32
    end

    def keyed_at(id : Int32) : Array(Int32)
      (@named ||= keys_at(&.naming.id))[id]? || [] of Int32
    end

    def keyed(key : String) : Item?
      @all.find { |item| item.key_text == key }
    end

    def put(item : Item, over : Item?) : Nil
      @all.delete(item)
      at = over.try { |held| @all.index(held) }
      at ? (@all[at] = item) : @all << item
      changed
    end

    def replace(item : Item, given : Array(Item)) : Nil
      at = @all.index(item) || return
      @all[at, 1] = given
      changed
    end

    def put_at(item : Item, at : Int32?) : Int32
      if at
        @all[at] = item
      else
        @all << item
      end
      changed

      at || @all.size - 1
    end

    def move_last(node : Node, at : Int32) : Nil
      last = @all.last?.as?(Node)
      return put(node, @all[at]) unless last && last.same?(node)

      @all.pop
      @all[at] = node
      changed
    end

    def substitute(& : Item -> Array(Item)?) : Nil
      substituted = [] of Item
      @all.each do |item|
        given = yield item
        given ? substituted.concat(given) : substituted << item
      end
      @all = substituted
      changed
    end

    def drop_entries(picked : Set(Int32)) : Nil
      @all = @all.each_with_index.reject { |item, at| item.is_a?(Entry) && picked.includes?(at) }.map(&.[0]).to_a
      changed
    end

    def placed(place : Int32) : Array(Entry)
      @all.compact_map { |item| item.as?(Entry).try { |entry| entry if entry.place == place } }
    end

    def remove(gone : Set(UInt64)) : Nil
      @all.reject! { |item| item.is_a?(Node) && gone.includes?(item.object_id) }
      changed
    end

    def insert(at : Int32, given : Array(Item)) : Nil
      @all[at, 0] = given
      changed
    end

    def order_all(ordered : Array(Item)) : Nil
      @all = ordered.dup
      changed
    end

    def order(ordered : Array(Node)) : Nil
      slots = @all.each_index.select { |index| @all[index].is_a?(Node) }.to_a
      slots.each_with_index { |slot, at| @all[slot] = ordered[at] }
      changed
    end

    def copy(& : Node -> Node) : Items
      Items.new(@all.map { |item| item.is_a?(Node) ? yield(item).as(Item) : item.with(item.value.clone) })
    end

    private def changed : self
      @nodes = nil
      @places = nil
      @value = nil
      @tally = nil
      @named = nil
      @written = nil
      self
    end

    private def keys_at(& : String -> K) : Hash(K, Array(Int32)) forall K
      found = {} of K => Array(Int32)
      @all.each_with_index do |item, at|
        key = item.as?(Entry).try(&.key) || next
        (found[yield key] ||= [] of Int32) << at
      end

      found
    end
  end
end
