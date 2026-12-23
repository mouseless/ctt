module Ctt::Trees
  alias NodeValue = Trees::Value | Node | Items | Refs

  class NodeValues
    include Enumerable({String, NodeValue})

    @places : Array(Int32)
    @held : Array(NodeValue)

    getter node_type : Schemas::NodeType

    def initialize(@node_type : Schemas::NodeType, size : Int32 = 0)
      @places = Array(Int32).new(size)
      @held = Array(NodeValue).new(size)
    end

    def size : Int32
      @places.size
    end

    def each(& : {String, NodeValue} ->) : Nil
      @places.each_with_index { |place, at| yield({node_type.key_at(place), @held[at]}) }
    end

    def each_key(& : String ->) : Nil
      @places.each { |place| yield node_type.key_at(place) }
    end

    def each_value(& : NodeValue ->) : Nil
      @held.each { |held| yield held }
    end

    def has_key?(attribute_key : String) : Bool
      !at(attribute_key).nil?
    end

    def []?(attribute_key : String) : NodeValue?
      at(attribute_key).try { |at| @held.unsafe_fetch(at) }
    end

    def []=(attribute_key : String, value : NodeValue) : NodeValue
      place = node_type.place(attribute_key)
      if at = @places.index(place)
        return @held[at] = value
      end

      @places << place
      @held << value

      value
    end

    def delete(attribute_key : String) : NodeValue?
      at = at(attribute_key) || return nil
      @places.delete_at(at)

      @held.delete_at(at)
    end

    def keep(attribute_key : String?) : Nil
      kept = attribute_key.try { |name| self[name]? }
      @places.clear
      @held.clear
      self[attribute_key] = kept if attribute_key && kept
    end

    def map!(& : NodeValue -> NodeValue) : Nil
      @held.map! { |held| yield held }
    end

    private def at(attribute_key : String) : Int32?
      @places.index(node_type.place(attribute_key))
    end
  end
end
