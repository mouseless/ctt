module Ctt::Functions
  struct Select
    def evaluate(call : Declarations::Value, context : Context) : Result
      if context.loaded && !call.endings.all?(&.rooted?)
        return Result.new(error: UnrootedSelectError.new(call.position, context.holder || context.node))
      end

      endings = started(call, context)
      entries = endings.all?(&.entries?)
      items = found(endings, context) { |given| given.item(keyed: entries) }

      Result.list(items, hash: entries)
    end

    def attachments(call : Declarations::Value, context : Context) : Array(Trees::Attachment)
      found(started(call, context), context, &.itself)
    end

    private def found(
      endings : Array(Ending), context : Context, & : Trees::Attachment -> T
    ) : Array(T) forall T
      placed = [] of {T, Ending::Place}
      endings.each do |ending|
        ending.each_attachment(context) { |found, place| placed << {yield(found), place} }
      end
      return placed.map(&.[0]) if placed.size < 2

      placed.sort! { |left, right| compare(left[1], right[1]) }
      firsts = placed.each_index.reject { |at| at > 0 && placed[at][1] == placed[at - 1][1] }

      firsts.map { |at| placed[at][0] }.to_a
    end

    private def compare(left : Ending::Place, right : Ending::Place) : Int32
      by_node = left[0].order(right[0])
      return by_node unless by_node == 0

      {left[1], left[2], left[3]} <=> {right[1], right[2], right[3]}
    end

    private def started(call : Declarations::Value, context : Context) : Array(Ending)
      endings = call.endings
      if endings.any?(&.computed?)
        selecting = context.copy_with(selecting: true)
        endings = endings.map(&.bound(selecting))
      end

      context.on_value ? endings.select(&.rooted?) : endings
    end
  end
end
