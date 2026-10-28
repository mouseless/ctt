module Bake
  class Run
    WHY     = "--why"
    WHY_NOT = "--why-not"

    getter model : Model
    getter sheet_count : Int32
    getter output : Path

    def initialize(@model : Model, @trace : Trace, @sheet_count : Int32, @emit : Set(String), @output : Path)
    end

    def files : Hash(String, JSON::Any)
      files = {} of String => JSON::Any
      @emit.each do |option|
        raise NotImplementedError.new("emit #{option}") unless option == "model"
        files[OPT_IN_FILES[option]] = @model.to_json_any
      end

      files
    end

    def why(selector : String) : String
      explainer.why(Parser.parse_selector(selector, WHY))
    end

    def why_not(selector : String) : String
      explainer.why_not(Parser.parse_selector(selector, WHY_NOT))
    end

    private def explainer : Explainer
      Explainer.new(@model, @trace)
    end
  end
end
