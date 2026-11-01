module Bake::Baking
  # What a run made, in memory: Write turns it into files, or answers --why
  # and --why-not from it.
  class Result
    MODEL   = "model"
    EXPORTS = [MODEL, "pages", "locale"]
    # Where a target that doesn't parse says the error is.
    TARGET = "target"

    getter model : Domain::Model

    def initialize(@model : Domain::Model, @trace : Trace)
    end

    # What an export writes; nil for one this run can't produce yet.
    def export(name : String) : JSON::Any?
      @model.to_json_any if name == MODEL
    end

    # Each value's history on the members the target names, a selector or,
    # when `id`, a full id; only `subject`'s when given.
    def ask_why(target : String, subject : String? = nil, *, id : Bool = false) : Output::Answer
      question = Output::Explainer::WHY
      hinted(explainer.why(target, id, members(target, subject, question, id), subject))
    end

    # Why the members the target names didn't get `subject`; every miss when
    # `subject` is nil.
    def ask_why_not(target : String, subject : String? = nil, *, id : Bool = false) : Output::Answer
      question = Output::Explainer::WHY_NOT
      hinted(explainer.why_not(target, id, members(target, subject, question, id), subject))
    end

    def why(target : String, subject : String? = nil, paint : Output::Paint = Output::Paint.plain, *, id : Bool = false) : String
      Output::AnswerText.new(paint).render(ask_why(target, subject, id: id))
    end

    def why_not(target : String, subject : String? = nil, paint : Output::Paint = Output::Paint.plain, *, id : Bool = false) : String
      Output::AnswerText.new(paint).render(ask_why_not(target, subject, id: id))
    end

    # A full id names every member with it, overloads included. A target that
    # isn't a selector but is a member's full id fails with a hint at `--id`.
    private def members(target : String, subject : String?, question : String, id : Bool) : Array(Domain::Member)
      return by_full_id(target) if id

      selector = begin
        Parsing::Parser.parse_selector(target, TARGET)
      rescue error : Diagnostics::SheetError
        raise error if by_full_id(target).empty?

        raise Diagnostics::SheetError.new(error.position, error.diagnostic.problem, Diagnostics::AskInspect.new(target, subject, question, id: true))
      end

      @model.members.select { |member| selector.matches?(member) }
    end

    # Nothing matched a selector that is a member's full id: suggest `--id`.
    private def hinted(answer : Output::Answer) : Output::Answer
      return answer unless answer.members.empty? && !answer.id && !by_full_id(answer.target).empty?

      answer.copy_with(hint: Diagnostics::AskInspect.new(answer.target, answer.name, answer.question, id: true))
    end

    private def by_full_id(target : String) : Array(Domain::Member)
      @model.members.select(&.full_id.==(target))
    end

    private def explainer : Output::Explainer
      Output::Explainer.new(@model, @trace)
    end
  end
end
