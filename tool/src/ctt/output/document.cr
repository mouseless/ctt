module Ctt::Output
  # What `--format json` or `yaml` prints: one document on stdout once the
  # command ends, the same data text output carries, without its layout.
  class Document
    # The keys an agent's document leaves out when they hold these.
    DEFAULTS = {"dry" => false, "id" => false, "misses" => false, "declared" => true}

    # The document as an agent gets it: a key holding its default left out,
    # `null` and an empty list too, so every line says something. A value is
    # data, kept whole.
    def self.lean(data : JSON::Any) : JSON::Any
      if hash = data.as_h?
        JSON::Any.new(
          hash.reject { |key, item| default?(key, item) }
            .to_h { |key, item| {key, key == "value" ? item : lean(item)} },
        )
      elsif array = data.as_a?
        JSON::Any.new(array.map { |item| lean(item) })
      else
        data
      end
    end

    private def self.default?(key : String, item : JSON::Any) : Bool
      return item.raw.nil? if key == "value"

      item.raw.nil? || item.as_a?.try(&.empty?) || DEFAULTS.fetch(key, nil) == item.raw
    end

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
