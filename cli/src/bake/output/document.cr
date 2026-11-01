module Bake::Output
  # What `--format json` or `yaml` prints: one document on stdout once the
  # command ends, the same data text output carries, without its layout.
  class Document
    def initialize(@dry : Bool)
      @files = [] of String
      @diagnostics = [] of Diagnostics::Diagnostic
      @answers = [] of Answer
    end

    def answer(answer : Answer) : Nil
      @answers << answer
    end

    def diagnostic(diagnostic : Diagnostics::Diagnostic) : Nil
      @diagnostics << diagnostic
    end

    def file(path : String) : Nil
      @files << path
    end

    def to_json(json : JSON::Builder) : Nil
      json.object do
        json.field "files", @files
        json.field "dry", @dry
        json.field "diagnostics", @diagnostics
        json.field("answers") { json.array { @answers.each { |answer| AnswerJson.new(json).write(answer) } } }
      end
    end
  end
end
