module Bake::Baking
  # What a run made, in memory: Write turns it into files, or answers --why
  # and --why-not from it.
  class Result
    WHY     = "--why"
    WHY_NOT = "--why-not"
    MODEL   = "model"
    EXPORTS = [MODEL, "pages", "locale"]

    getter model : Domain::Model

    def initialize(@model : Domain::Model, @trace : Trace)
    end

    # What an export writes; nil for one this run can't produce yet.
    def export(name : String) : JSON::Any?
      @model.to_json_any if name == MODEL
    end

    # Each value's history on the members the selector matches; only
    # `subject`'s when given.
    def ask_why(selector : String, subject : String? = nil) : Output::Answer
      explainer.why(Parsing::Parser.parse_selector(selector, WHY), subject)
    end

    # Why the members the selector matches didn't get `subject`; every miss when
    # `subject` is nil.
    def ask_why_not(selector : String, subject : String? = nil) : Output::Answer
      explainer.why_not(Parsing::Parser.parse_selector(selector, WHY_NOT), subject)
    end

    def why(selector : String, subject : String? = nil, paint : Output::Paint = Output::Paint.plain) : String
      Output::AnswerText.new(paint).render(ask_why(selector, subject))
    end

    def why_not(selector : String, subject : String? = nil, paint : Output::Paint = Output::Paint.plain) : String
      Output::AnswerText.new(paint).render(ask_why_not(selector, subject))
    end

    private def explainer : Output::Explainer
      Output::Explainer.new(@model, @trace)
    end
  end
end
