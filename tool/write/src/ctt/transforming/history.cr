module Ctt::Transforming
  struct HistoryLine
    def self.items_of(json : String) : Array(String)
      parsed = JSON.parse(json)
      list = parsed.as_a?.try(&.map(&.to_json))
      hash = parsed.as_h?.try(&.map { |key, item| "#{key.to_json} #{item.to_json}" })
      found = list || hash
      return [json] if found.nil? || found.empty?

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

      written.try { |text| return [text] }
      return [] of String if action.add? || action.remove?

      held = value || return [] of String

      HistoryLine.items_of(held)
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
      @misses[{rule.position, node.index}]?
    end
  end
end
