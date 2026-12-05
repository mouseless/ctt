module Ctt::Functions
  struct Move
    def order(items : Array(Listed), call : Declarations::Value, context : Context) : Array(Int32) | Error
      item, position = call.args
      kept = items.each_index.to_a
      from = kept.find { |index| names?(items[index], item) } || return lacking(item, kept, context)
      kept.delete(from)

      at = place(position, kept.size, context, item.text, listed: false) do |neighbour|
        kept.index { |index| names?(items[index], neighbour) }
      end
      return at if at.is_a?(Error)

      kept.insert(at, from)
    end

    private def lacking(item : Declarations::Value, kept : Array(Int32), context : Context) : Array(Int32)
      context.missing.try(&.report(item.position, item.text, nil, listed: false))

      kept
    end

    private def names?(listed : Listed, item : Declarations::Value) : Bool
      id = Move.id_name(item.syntax)
      case listed
      in Trees::Node
        id ? Selectors::IdSelector.new(id, item.position, item.syntax.exact).matches?(listed) : listed.id.text == item.text
      in Entry     then id.nil? && listed[0] == item.text
      in JSON::Any then id.nil? && listed.as_s? == item.text
      end
    end
  end
end
