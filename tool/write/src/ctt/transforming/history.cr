module Ctt::Transforming
  struct HistoryLine
    VALUE_SLOT = "<value>"

    def self.items_of(
      json : String, bare : Bool = false,
      listing : Attributes::EnumType? = nil,
    ) : Array(String)
      parsed = JSON.parse(json)
      shown = ->(item : JSON::Any) do
        word = item.as_s?.try { |text| text if bare || listing.try(&.lists?(text)) }

        word || item.to_json
      end
      list = parsed.as_a?.try(&.map { |item| shown.call(item) })
      hash = parsed.as_h?.try(&.map { |key, item| "#{key.to_json} #{shown.call(item)}" })
      found = list || hash
      return [shown.call(parsed)] if found.nil? || found.empty?

      found
    rescue JSON::ParseException
      [json]
    end

    def self.own_id(node : Trees::Node) : String
      node.id.generated? ? node.shown_id : node.id.text
    end

    def self.attachment_text(attachment : Trees::Attachment) : String?
      attribute = attachment.attribute || return nil
      place = "#{attachment.anchor.shown_ref_id}::#{attribute.naming.kebab}"
      attachment.key.try { |key| return "entry #{place} > ##{key.naming.selector_name}" }

      "#{attachment.value.to_json} in #{place}"
    end

    def items : Array(String)
      attached.try { |attachment| HistoryLine.attachment_text(attachment).try { |text| return [text] } }

      if node = attached.try(&.anchor) || built
        return [node.root? ? node.node_type.keyword : "#{HistoryLine.own_id(node).to_json} #{node.node_type.keyword}"]
      end

      said = written.try { |text| [text] } || [] of String
      return said unless written == Syntax::Value::WORD_AUTO || said.empty?
      return [VALUE_SLOT] if slot
      return said if action.add? || action.remove?

      held = value || return said

      HistoryLine.items_of(held, json, listing)
    end
  end

  class History
    def rank(rule : Syntax::Rule, name : String) : Int32
      first, first_name = @first_ranks[rule.position]? || return -1
      name_id = name.naming.id
      return first if name_id == first_name

      @later_name_ranks[{rule.position, name_id}]? || first
    end

    def misses(rule : Syntax::Rule, node : Trees::Node) : Array({Int32, Selectors::Miss})?
      @snapshots.try(&.misses(rule, node))
    end
  end
end
