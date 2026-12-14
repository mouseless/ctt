module Ctt::Extensions
  class KeyedChildren
    @places : Hash(String, Int32)? = nil
    @others : Hash(String, Trees::Node)? = nil

    def initialize(@node : Trees::Node, @attribute_key : String)
    end

    def keyed(key : String?) : Trees::Item?
      key = key || return nil
      held = items || return nil
      places = self.places
      at = places[key]? || return nil
      found = held.all[at]?
      return found if found && current?(found, key)

      places.delete(key)
      held.all.each_with_index do |item, place|
        next unless current?(item, key)

        places[key] = place

        return item
      end

      nil
    end

    def keyed_node(key : String?) : Trees::Node?
      keyed(key).as?(Trees::Node)
    end

    def place(key : String?) : Int32?
      keyed(key).try { places[key.not_nil!]? }
    end

    def holder(key : String) : Trees::Node?
      others = self.others
      found = others[key]? || return nil
      return found if found.id.text == key && found.attribute != @attribute_key && !found.removed?

      others.delete(key)
      @node.children.find { |child| child.attribute != @attribute_key && child.id.text == key }
    end

    def placed(key : String?, at : Int32) : Nil
      key.try { |text| places[text] = at }
    end

    def built(child : Trees::Node) : Nil
      places = @places || return
      held = items || return
      return unless held.all.last?.as?(Trees::Node).try(&.same?(child))

      places[child.id.text] ||= held.all.size - 1
    end

    private def places : Hash(String, Int32)
      @places ||= begin
        found = {} of String => Int32
        items.try &.all.each_with_index { |item, at| item.key_text.try { |key| found[key] ||= at } }

        found
      end
    end

    private def others : Hash(String, Trees::Node)
      @others ||= begin
        found = {} of String => Trees::Node
        @node.children.each { |child| found[child.id.text] ||= child unless child.attribute == @attribute_key }

        found
      end
    end

    private def current?(item : Trees::Item, key : String) : Bool
      return item.key == key if item.is_a?(Trees::Entry)

      item.key_text == key && !item.removed?
    end

    private def items : Trees::Items?
      @node.values[@attribute_key]?.as?(Trees::Items)
    end
  end
end
