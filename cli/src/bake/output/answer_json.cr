module Bake::Output
  # Writes an answer as JSON: the data `AnswerText` lays out as text.
  class AnswerJson
    CHANGES = {Baking::Trace::FROM_MODEL => "from-model"}
    MISSED  = "missed"

    def initialize(@json : JSON::Builder)
    end

    def write(answer : Answer) : Nil
      question = answer.question
      @json.object do
        @json.field "target", question.target
        @json.field "selector", question.selector
        @json.field "id", question.id
        @json.field "property", question.property
        @json.field "misses", question.misses
        @json.field("members") { @json.array { answer.members.each { |member| member_json(member) } } }
        @json.field "truncated", true if answer.stopped
        @json.field "hint", answer.hint.try { |step| NextStepText.render(step) }
      end
    end

    private def member_json(member : MemberAnswer) : Nil
      @json.object do
        @json.field "member", member.member.full_id
        @json.field "kind", member.member.kind.keyword
        @json.field("names") { @json.array { member.names.each { |name| name_json(name) } } }
      end
    end

    private def name_json(name : NameAnswer) : Nil
      @json.object do
        @json.field "name", name.name
        @json.field "has", name.has
        name.rules.try { |rules| @json.field "rules", rules }
        @json.field("history") { @json.array { name.lines.each { |line| line_json(line) } } }
      end
    end

    private def line_json(line : HistoryLine) : Nil
      entry = line.entry
      @json.object do
        @json.field "standing", line.standing
        @json.field "change", CHANGES[entry.verb]? || entry.verb
        @json.field("value") { json_value(entry.value) }
        @json.field "paths", entry.paths
        @json.field("rule") do
          if rule = entry.rule
            rule_json(rule, entry.order.to_s)
          else
            @json.null
          end
        end
      end
    end

    private def line_json(line : MissLine) : Nil
      @json.object do
        @json.field "standing", false
        @json.field "change", MISSED
        @json.field "expected", line.miss.segments.join(&.[0])
        @json.field "paths", line.paths
        @json.field("rule") { rule_json(line.rule, line.order) }
      end
    end

    private def rule_json(rule : Syntax::Rule, order : String) : Nil
      @json.object do
        @json.field "file", rule.position.file
        @json.field "line", rule.position.line
        @json.field "column", rule.position.column
        @json.field "order", order
        @json.field "selectors", rule.selectors.map(&.text)
        @json.field "reason", rule.reason
      end
    end

    # Trace values are JSON, from a sheet's literals or the model.
    private def json_value(text : String?) : Nil
      return @json.null unless text

      JSON.parse(text).to_json(@json)
    end
  end
end
