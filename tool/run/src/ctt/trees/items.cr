module Ctt::Trees
  class Items
    def place_of(node : Node) : {Int32, Int32}?
      places = @places ||= placing
      at = places[node.object_id]? || return nil

      {at, @kept}
    end

    private def placing : Hash(UInt64, Int32)
      places = {} of UInt64 => Int32
      @kept = 0
      @all.each do |item|
        next if item.is_a?(Node) && item.removed?

        places[item.object_id] = @kept if item.is_a?(Node)
        @kept += 1
      end

      places
    end
  end
end
