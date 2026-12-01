module Ctt::Transforming
  class Requests
    @asked = {} of {Trees::Node, String} => Position
    @unfilled = {} of {Trees::Node, String, Int32} => Position
    @mapped = {} of {Trees::Node, String} => Position
    @filled_by = {} of {Trees::Node, String} => Position
    @building = {} of Position => Set(Trees::Node)
    @sourceless = {} of Position => {Set(Trees::Node), String, String}

    def ask(node : Trees::Node, attribute_key : String, at : Position) : Nil
      @asked[{node, attribute_key}] ||= at
    end

    def withdraw(node : Trees::Node, attribute_key : String) : Nil
      @asked.delete({node, attribute_key})
    end

    def each(& : Trees::Node, String, Position ->) : Nil
      @asked.each { |(node, attribute_key), at| yield node, attribute_key, at }
    end

    def ask_mapped(node : Trees::Node, attribute_key : String, at : Position) : Nil
      @mapped[{node, attribute_key}] ||= at
    end

    def withdraw_mapped(node : Trees::Node, attribute_key : String) : Nil
      @mapped.delete({node, attribute_key})
    end

    def each_mapped(& : Trees::Node, String, Position ->) : Nil
      @mapped.each { |(node, attribute_key), at| yield node, attribute_key, at }
    end

    def leave_unfilled(node : Trees::Node, attribute_key : String, place : Int32, at : Position) : Nil
      @unfilled[{node, attribute_key, place}] ||= at
    end

    def filled_by(node : Trees::Node, attribute_key : String, at : Position) : Nil
      @filled_by[{node, attribute_key}] ||= at
    end

    def unfill(node : Trees::Node, attribute_key : String, places : Range(Int32, Int32)) : Nil
      at = @filled_by[{node, attribute_key}]? || return
      places.each { |place| leave_unfilled(node, attribute_key, place, at) }
    end

    def fill_again(node : Trees::Node, attribute_key : String) : Nil
      @unfilled.reject! { |(on, key, _), _| on == node && key == attribute_key }
    end

    def each_unfilled(& : Trees::Node, String, Int32, Position ->) : Nil
      @unfilled.each { |(node, attribute_key, place), at| yield node, attribute_key, place, at }
    end

    def building(at : Position, node : Trees::Node) : Nil
      (@building[at] ||= Set(Trees::Node).new) << node
    end

    def sourceless(at : Position, node : Trees::Node, attribute : String, selectors : String) : Nil
      (@sourceless[at] ||= {Set(Trees::Node).new, attribute, selectors})[0] << node
    end

    def each_nothing_built(& : Position, String, String ->) : Nil
      @sourceless.each do |at, (nodes, attribute, selectors)|
        yield at, attribute, selectors if nodes.size == @building[at]?.try(&.size)
      end
    end
  end
end
