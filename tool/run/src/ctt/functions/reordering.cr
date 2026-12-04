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

    def values_or_entries(held : JSON::Any, call : Declarations::Value, context : Context) : JSON::Any | Error
      if hash = held.as_h?
        entries = reordered(hash.to_a, call, context)

        return entries.is_a?(Error) ? entries : JSON::Any.new(entries.to_h)
      end

      values = reordered(held.as_a, call, context)
      values.is_a?(Error) ? values : JSON::Any.new(values)
    end

    def reorder_children(node : Trees::Node, attribute_key : String, call : Declarations::Value, context : Context) : Bool | Error
      held = node.json[attribute_key]?.try(&.as_a?) || return false
      items = node.items(attribute_key).to_h { |item| {item.json.object_id, item} }
      listed = held.compact_map { |value| value.as_h?.try { |object| items[object.object_id]? } }
      reordered = reordered(listed, call, context)
      return reordered if reordered.is_a?(Error)
      return false if reordered == listed

      held.replace(reordered.map { |item| JSON::Any.new(item.json) })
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

    def apply(held : Array(JSON::Any)?, values : Array(JSON::Any)) : JSON::Any?
      held.try { |list| JSON::Any.new(list) }
    end

    def action : Transforming::Action
      Transforming::Action::Edit
    end
  end
end
