module Bake::Output
  # Writes an answer as JSON: the data `AnswerText` lays out as text.
  class AnswerJson
    CHANGES = {Baking::Trace::FROM_MODEL => "from-model"}

    def initialize(@json : JSON::Builder)
    end

    def write(answer : Answer) : Nil
      @json.object do
        @json.field "question", answer.question
        @json.field "target", answer.target
        @json.field "id", answer.id
        @json.field "name", answer.name
        @json.field("members") { @json.array { answer.members.each { |member| member_json(member, answer.question) } } }
        @json.field "hint", answer.hint.try { |step| NextStepText.render(step) }
      end
    end

    private def member_json(member : MemberAnswer, question : String) : Nil
      @json.object do
        @json.field "member", member.member.full_id
        @json.field "kind", member.member.kind.keyword
        if question == Explainer::WHY
          @json.field("values") { @json.array { member.values.each { |value| value_json(value) } } }
        else
          @json.field("names") { @json.array { member.names.each { |name| name_json(name) } } }
        end
      end
    end

    private def value_json(value : ValueHistory) : Nil
      @json.object do
        @json.field "name", value.name
        @json.field("history") { @json.array { value.lines.each { |line| line_json(line) } } }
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

    private def name_json(name : NameMisses) : Nil
      @json.object do
        @json.field "name", name.name
        @json.field "rules", name.rules
        @json.field("misses") { @json.array { name.misses.each { |miss| miss_json(miss) } } }
        @json.field("removal") do
          if removal = name.removal
            @json.object do
              @json.field "change", CHANGES[removal.verb]? || removal.verb
              @json.field("rule") { rule_json(removal.rule.not_nil!, removal.order.to_s) }
            end
          else
            @json.null
          end
        end
      end
    end

    private def miss_json(miss : MissLine) : Nil
      @json.object do
        @json.field "paths", miss.paths
        @json.field "expected", miss.miss.segments.join(&.[0])
        @json.field("rule") { rule_json(miss.rule, miss.order) }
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
