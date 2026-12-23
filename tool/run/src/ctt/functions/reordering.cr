module Ctt::Functions
  abstract struct ReorderingFunction
    abstract def order(items : Array(Trees::Item), call : Declarations::Value, context : Context) : Array(Int32) | Error

    def reordered(items : Array(T), call : Declarations::Value, context : Context) : Array(T) | Error forall T
      reordered(items, call, context, &.as(Trees::Item))
    end

    def reordered(
      items : Array(T), call : Declarations::Value, context : Context, & : T -> Trees::Item
    ) : Array(T) | Error forall T
      order = order(items.map { |item| yield item }, call, context)
      order.is_a?(Error) ? order : order.map { |index| items[index] }
    end

    def reorder_children(
      node : Trees::Node,
      attribute_key : String,
      call : Declarations::Value,
      context : Context,
    ) : Bool | Error
      listed = node.values[attribute_key]?.as?(Trees::Items).try(&.all) || return false
      reordered = reordered(listed, call, context)
      return reordered if reordered.is_a?(Error)
      return false if reordered == listed

      node.order_all_items(attribute_key, reordered)
      true
    end

    def attachments(
      held : Array(Trees::Attachment),
      call : Declarations::Value,
      context : Context,
    ) : Array(Trees::Attachment) | Error
      reordered(held, call, context, &.item)
    end

    def edit(
      items : Trees::Items?,
      values : Array(Trees::Value),
      call : Declarations::Value,
      context : Context,
    ) : Trees::Items? | Error
      held = items || return nil
      reordered = reordered(held.all, call, context)
      return reordered if reordered.is_a?(Error)

      Trees::Items.new(reordered)
    end

    def action : Transforming::Action
      Transforming::Action::Edit
    end
  end
end
