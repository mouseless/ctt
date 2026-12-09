module Ctt::Functions
  abstract struct ReorderingFunction
    abstract def order(items : Array(Listed), call : Declarations::Value, context : Context) : Array(Int32) | Error

    def reordered(items : Array(T), call : Declarations::Value, context : Context) : Array(T) | Error forall T
      reordered(items, call, context, &.as(Listed))
    end

    def reordered(
      items : Array(T),
      call : Declarations::Value,
      context : Context,
      & : T -> Listed
    ) : Array(T) | Error forall T
      order = order(items.map { |item| yield item }, call, context)
      order.is_a?(Error) ? order : order.map { |index| items[index] }
    end

    def values_or_entries(held : Trees::Value, call : Declarations::Value, context : Context) : Trees::Value | Error
      if hash = held.as_h?
        entries = reordered(hash.to_a, call, context)

        return entries.is_a?(Error) ? entries : Trees::Value.new(entries.to_h)
      end

      values = reordered(held.as_a, call, context)
      values.is_a?(Error) ? values : Trees::Value.new(values)
    end

    def reorder_children(
      node : Trees::Node,
      attribute_key : String,
      call : Declarations::Value,
      context : Context,
    ) : Bool | Error
      listed = node.values[attribute_key]?.as?(Trees::Items).try(&.all) || return false
      reordered = reordered(listed, call, context) { |item| Functions.listed(item) }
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
      reordered(held, call, context) { |attachment| attached_item(attachment) }
    end

    private def attached_item(attachment : Trees::Attachment) : Listed
      attachment.entry || attachment.value || attachment.anchor
    end

    def apply(held : Array(Trees::Value)?, values : Array(Trees::Value)) : Array(Trees::Value)?
      held.try { |list| list }
    end

    def action : Transforming::Action
      Transforming::Action::Edit
    end
  end
end
