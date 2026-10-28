module Bake::Baking
  class Run
    WHY     = "--why"
    WHY_NOT = "--why-not"

    getter model : Domain::Model
    getter sheet_count : Int32
    getter output : Path
    getter warnings : Array(Diagnostics::Diagnostic)

    def initialize(@model : Domain::Model, @trace : Trace, @sheet_count : Int32, @emit : Set(String), @output : Path, @warnings : Array(Diagnostics::Diagnostic))
    end

    def files : Hash(String, JSON::Any)
      files = {} of String => JSON::Any
      @emit.each do |option|
        raise NotImplementedError.new("emit #{option}") unless option == "model"
        files[OPT_IN_FILES[option]] = @model.to_json_any
      end

      files
    end

    def why(selector : String, paint : Output::Paint = Output::Paint.plain) : String
      Output::Explainer.new(@model, @trace, paint).why(Parsing::Parser.parse_selector(selector, WHY))
    end

    # Why the members the selector matches didn't get `subject`; every miss when
    # `subject` is nil.
    def why_not(selector : String, subject : String? = nil, paint : Output::Paint = Output::Paint.plain) : String
      Output::Explainer.new(@model, @trace, paint).why_not(Parsing::Parser.parse_selector(selector, WHY_NOT), subject)
    end
  end
end
