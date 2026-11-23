module Ctt::Output
  class AnswerJson
    # What a line meant to do, by the trace's verb; `init` is what the tree
    # already had.
    ACTIONS = {
      Explainer::ADDED               => "add",
      Explainer::REMOVED             => "remove",
      Transforming::Trace::EDITED    => "edit",
      Transforming::Trace::FROM_TREE => "init",
    }

    # What came of it.
    APPLIED   = "applied"
    UNCHANGED = "unchanged"
    MISSED    = "missed"
    ADD       = "add"
    EDIT      = "edit"

    def initialize(@json : JSON::Builder)
    end

    def write(answer : Answer) : Nil
      question = answer.question
      @json.object do
        @json.field "target", question.target
        @json.field "selector", question.selector
        @json.field "id", question.id
        @json.field "misses", question.misses
        question.misses_selector.try { |selector| @json.field "misses-selector", selector }
        @json.field("nodes") { @json.array { answer.nodes.each { |found| node_json(found) } } }
        @json.field "truncated", true if answer.stopped
        @json.field "hint", answer.hint.try { |step| NextStepText.render(step) }
      end
    end

    private def node_json(found : NodeAnswer) : Nil
      @json.object do
        @json.field "node", found.node.ref_id
        @json.field "type", found.node.node_type.keyword
        @json.field("names") { @json.array { found.names.each { |name| name_json(name) } } }
      end
    end

    private def name_json(name : NameAnswer) : Nil
      @json.object do
        @json.field "name", name.name
        @json.field "has", name.has
        @json.field "declared", name.declared
        name.rules.try { |rules| @json.field "rules", rules }
        @json.field("history") { @json.array { name.lines.each { |line| line_json(line, name) } } }
      end
    end

    private def line_json(line : HistoryLine, name : NameAnswer) : Nil
      entry = line.entry
      @json.object do
        @json.field "standing", line.standing
        @json.field "action", ACTIONS[entry.verb]
        @json.field "result", entry.unchanged ? UNCHANGED : APPLIED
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

    # A miss would have added the name, or edited it when it's a property or
    # a field.
    private def line_json(line : MissLine, name : NameAnswer) : Nil
      @json.object do
        @json.field "standing", false
        @json.field "action", name.edited ? EDIT : ADD
        @json.field "result", MISSED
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

    # Trace values are JSON, from a sheet's literals or the tree.
    private def json_value(text : String?) : Nil
      return @json.null unless text

      JSON.parse(text).to_json(@json)
    end
  end
end
