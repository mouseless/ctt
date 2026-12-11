module Ctt::Functions
  struct Move
    def self.id_selector(item : Declarations::Value) : Selectors::IdSelector?
      Move.id_name(item.syntax).try { |id| Selectors::IdSelector.new(id, item.position, item.syntax.exact) }
    end

    def order(items : Array(Listed), call : Declarations::Value, context : Context) : Array(Int32) | Error
      item, position = call.args
      found = named(items, item, context)
      return found if found.is_a?(Error)

      kept = items.each_index.to_a
      return lacking(item, kept, context) if found.empty?

      kept -= found
      at = place(position, kept.size, context, Positioning.shown(item), listed: false) do |neighbour|
        named(kept.map { |index| items[index] }, neighbour, context)
      end
      return at if at.is_a?(Error)

      kept[0, at] + found + kept[at..]
    end

    private def lacking(item : Declarations::Value, kept : Array(Int32), context : Context) : Array(Int32)
      context.missing.try(&.report(item.position, Positioning.shown(item), nil, listed: false))

      kept
    end
  end
end
