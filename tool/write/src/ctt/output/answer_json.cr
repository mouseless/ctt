module Ctt::Output
  class AnswerJson
    ACTIONS = {
      Transforming::Action::Init   => "init",
      Transforming::Action::Add    => "add",
      Transforming::Action::Edit   => "edit",
      Transforming::Action::Remove => "remove",
    }

    RESULT_APPLIED   = "applied"
    RESULT_UNCHANGED = "unchanged"
    RESULT_MISSED    = "missed"

    CONFIG = "config"

    def initialize(@json : JSON::Builder)
    end

    def write(answer : Answer) : Nil
      question = answer.question
      @json.object do
        @json.field "rule-kind", question.rule_kind
        @json.field "selector", question.selector
        @json.field "id", question.id
        @json.field "misses", question.misses
        question.misses_selector.try { |selector| @json.field "misses-selector", selector }
        @json.field("nodes") { @json.array { answer.nodes.each { |found| node_json(found) } } }
        @json.field "truncated", true if answer.stopped
        answer.unreached.try { |why| unreached_json(why) }
        @json.field "hint", answer.hint.try { |hint| NextStepText.new(hint).to_s }
      end
    end

    private def unreached_json(why : Unreached) : Nil
      @json.field("unreached") do
        @json.object do
          why.node_type.try { |node_type| @json.field "type", node_type }
          why.attribute.try { |attribute| @json.field "attribute", attribute }
        end
      end
    end

    private def node_json(found : NodeAnswer) : Nil
      @json.object do
        @json.field "node", found.node.ref_id
        @json.field "type", found.node.node_type.keyword
        found.node.attachment.try { |attachment| @json.field("attachment") { attachment_json(attachment) } }
        @json.field("names") { @json.array { found.names.each { |name| name_json(name) } } }
      end
    end

    private def name_json(name : NameAnswer) : Nil
      @json.object do
        @json.field "name", name.name
        @json.field "has", name.has
        @json.field "declared", name.declared
        inherited_json(name)
        name.rules.try { |rules| @json.field "rules", rules }
        @json.field "unattached", true if name.unattached
        @json.field("history") { @json.array { name.lines.each { |line| line_json(line, name) } } }
      end
    end

    private def attachment_json(attachment : Trees::Attachment) : Nil
      anchor = attachment.anchor
      attribute = attachment.attribute
      return @json.object { @json.field "node", anchor.ref_id } unless attribute

      if key = attachment.key
        return @json.object do
          @json.field("entry") do
            @json.object do
              @json.field "node", anchor.ref_id
              @json.field "attribute", attribute.naming.kebab
              @json.field "key", key
            end
          end
        end
      end

      @json.object do
        @json.field("value") do
          @json.object do
            @json.field "node", anchor.ref_id
            @json.field "attribute", attribute.naming.kebab
            @json.field("value") { (attachment.value || JSON::Any.new(nil)).to_json(@json) }
          end
        end
      end
    end

    private def inherited_json(name : NameAnswer) : Nil
      return @json.field("inherited-from", CONFIG) if name.from_config

      node = name.inherited_from || return
      @json.field("inherited-from") do
        @json.object do
          @json.field "node", node.ref_id
          @json.field "type", node.node_type.keyword
        end
      end
    end

    private def line_json(line : Transforming::HistoryLine, name : NameAnswer) : Nil
      entry = line
      @json.object do
        @json.field "standing", line.standing
        @json.field "action", ACTIONS[entry.action]
        @json.field "result", entry.unchanged ? RESULT_UNCHANGED : RESULT_APPLIED
        if attachment = entry.attached
          @json.field("attachment") { attachment_json(attachment) }
        else
          @json.field("value") { value_json(entry) }
        end
        entry.built.try { |node| name.union_kind.try(&.type_json(@json, node)) }
        @json.field "paths", entry.paths
        @json.field("rule") do
          if rule = entry.rule
            rule_json(rule, entry.order.to_s, entry.declared)
          elsif at = entry.config
            setting_json(at)
          else
            @json.null
          end
        end
      end
    end

    private def line_json(line : MissLine, name : NameAnswer) : Nil
      @json.object do
        @json.field "standing", false
        @json.field "action", ACTIONS[name.edited ? Transforming::Action::Edit : Transforming::Action::Add]
        @json.field "result", RESULT_MISSED
        @json.field "expected", line.miss.segments.join(&.[0])
        @json.field "paths", line.paths
        @json.field("rule") { rule_json(line.rule, line.order, line.declared) }
      end
    end

    private def rule_json(rule : Syntax::Rule, order : String, declared : Position?) : Nil
      @json.object do
        @json.field "file", rule.position.file
        @json.field "line", rule.position.line
        @json.field "column", rule.position.column
        @json.field("declaration") { declared_json(declared) }
        @json.field "order", order
        @json.field "selectors", rule.selectors.map(&.text)
        @json.field "reason", rule.reason
      end
    end

    private def declared_json(at : Position?) : Nil
      return @json.null unless at

      @json.object do
        @json.field "line", at.line
        @json.field "column", at.column
      end
    end

    private def setting_json(at : Position) : Nil
      @json.object do
        @json.field "file", at.file
        @json.field "line", at.line
        @json.field "column", at.column
        @json.field "declaration", nil
        @json.field "order", AnswerText::MARK_INIT
        @json.field "selectors", [AnswerText::CONFIG]
        @json.field "setting", true
        @json.field "reason", nil
      end
    end

    private def value_json(entry : Transforming::HistoryLine) : Nil
      return @json.string(Transforming::HistoryLine::VALUE_SLOT) if entry.slot
      return @json.string(entry.value) if entry.named

      json_value(entry.value)
    end

    private def json_value(text : String?) : Nil
      return @json.null unless text

      JSON.parse(text).to_json(@json)
    rescue JSON::ParseException
      @json.string(text)
    end
  end
end
