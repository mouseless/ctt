module Ctt::Diagnostics
  struct Diagnostic
    HINT = "hint:"

    def hint_text : String?
      hint.try { |hint| Output::NextStepText.new(hint).to_s }
    end

    def to_json(json : JSON::Builder) : Nil
      json.object do
        json.field "code", code
        json.field "file", file
        json.field "line", line
        json.field "column", column
        json.field "severity", severity
        json.field "message", problem
        json.field "hint", hint_text
        json.field "more", more if more > 0
      end
    end
  end
end
