module Ctt::Functions
  struct Select
    def evaluate(call : Declarations::Value, context : Context) : Result
      if context.loaded && !call.selectors.all?(&.compounds.first.root?)
        return Result.new(error: UnrootedSelectError.new(call.position, context.holder || context.node))
      end

      selectors = started(call, context)
      entries = selectors.all? { |selector| Ending.new(selector).entries? }
      items = found(selectors, context) { |given| given.item(keyed: entries) }

      Result.list(items, hash: entries)
    end

    def attachments(call : Declarations::Value, context : Context) : Array(Trees::Attachment)
      found(started(call, context), context, &.itself)
    end

    private def found(
      selectors : Array(Syntax::Selector), context : Context, & : Trees::Attachment -> T
    ) : Array(T) forall T
      placed = [] of {T, Ending::Place}
      selectors.each do |selector|
        Ending.new(selector).each_attachment(context) { |found, place| placed << {yield(found), place} }
      end

      order = Trees::TreeOrder.new
      placed.sort! { |left, right| compare(order, left[1], right[1]) } if placed.size > 1
      firsts = placed.each_index.reject { |at| at > 0 && placed[at][1] == placed[at - 1][1] }

      firsts.map { |at| placed[at][0] }.to_a
    end

    private def compare(order : Trees::TreeOrder, left : Ending::Place, right : Ending::Place) : Int32
      by_node = order.compare(left[0], right[0])
      return by_node unless by_node == 0

      {left[1], left[2], left[3]} <=> {right[1], right[2], right[3]}
    end

    private def started(call : Declarations::Value, context : Context) : Array(Syntax::Selector)
      selectors = call.selectors.map(&.bound(context.copy_with(selecting: true)))
      return selectors unless context.on_value

      selectors.select(&.compounds.first.root?)
    end
  end
end
