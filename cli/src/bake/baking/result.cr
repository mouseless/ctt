module Bake::Baking
  # A traced run's program and its model as it was before, to run again for
  # misses, watching only the members asked about: snapshotting every member
  # for every changing rule would cost rules × members.
  record Replay, program : Program, model : Domain::Model do
    def trace(members : Array(Domain::Member)) : Trace
      program.replay(model.copy, members.map(&.index))
    end
  end

  # What a run made, in memory: Write turns it into files, or inspect answers
  # from it.
  class Result
    MODEL   = "model"
    EXPORTS = [MODEL, "pages", "locale"]
    # Where a selector that doesn't parse says the error is.
    SELECTOR = "selector"
    # Where a target that isn't built yet says the error is.
    TARGET      = "target"
    ANNOTATIONS = "annotations"
    TARGETS     = [ANNOTATIONS, "relations", "slots", "nodes"]
    PSEUDO      = "::"
    # `file:line:column`, a rule's location: what a selector never ends with.
    LOCATION = /:\d+:\d+\z/

    getter model : Domain::Model

    def initialize(@model : Domain::Model, @trace : Trace, @replay : Replay? = nil)
    end

    # What an export writes; nil for one this run can't produce yet.
    def export(name : String) : JSON::Any?
      @model.to_json_any if name == MODEL
    end

    # What hit the members the selector names and, with `misses`, what
    # didn't; for a rule's location, every member it touched.
    def inspect(question : Output::Question, limit : Int32 = Output::Explainer::LIMIT) : Output::Answer
      if at = location(question.selector, question.id)
        raise Diagnostics::NotSupportedError.new(at, "--misses on a rule") if question.misses

        return explainer.inspect_rule(question, rule_at(at))
      end

      target = question.target
      raise NotBuiltTargetError.new(TARGET, target.to_s) unless target == ANNOTATIONS

      pseudo, members = members(question)
      judged = @replay.try(&.trace(members)) if question.misses
      hinted(explainer(judged).inspect(question, members, pseudo, limit))
    end

    # `file:line:column`, a rule's location: what a selector, whose kinds start
    # with a letter, never ends with. Never one with `id`.
    private def location(selector : String, id : Bool) : Position?
      return nil if id

      rest, _, column = selector.rpartition(':')
      file, _, line = rest.rpartition(':')
      return nil if file.empty?

      line.to_i?.try { |row| column.to_i?.try { |col| Position.new(file, row, col) } }
    end

    private def rule_at(at : Position) : Syntax::Rule
      @trace.rules.find(&.rule.position.==(at)).try(&.rule) || raise NoRuleError.new(at)
    end

    # The annotation the pseudo-element names, and the members. A full id
    # names every member with it, overloads included. A selector that doesn't
    # parse but is a member's full id fails with a hint at `--id`.
    private def members(question : Output::Question) : {String?, Array(Domain::Member)}
      if question.id
        full_id, _, pseudo = question.selector.partition(PSEUDO)

        return {pseudo.presence, by_full_id(full_id)}
      end

      selector = begin
        Parsing::Parser.parse_selector(question.selector, SELECTOR)
      rescue error : Diagnostics::SheetError
        raise error if by_full_id(question.selector.partition(PSEUDO)[0]).empty?

        raise error.with_hint(id_hint(question))
      end

      {selector.compounds.last.pseudo_element.try(&.name), @model.members.select { |member| selector.matches?(member) }}
    end

    # Nothing matched a selector that is a member's full id: suggest `--id`.
    private def hinted(answer : Output::Answer) : Output::Answer
      question = answer.question
      return answer unless answer.members.empty? && !question.id && !by_full_id(question.selector.partition(PSEUDO)[0]).empty?

      answer.copy_with(hint: id_hint(question))
    end

    private def id_hint(question : Output::Question) : Diagnostics::AskInspect
      Diagnostics::AskInspect.new(question.target.to_s, question.selector, question.property, id: true, misses: question.misses)
    end

    private def by_full_id(full_id : String) : Array(Domain::Member)
      @model.members.select(&.full_id.==(full_id))
    end

    private def explainer(judged : Trace? = nil) : Output::Explainer
      Output::Explainer.new(@model, @trace, judged || @trace)
    end
  end
end
