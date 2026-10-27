require "json"
require "./bake/*"

module Bake
  VERSION = "0.1.0"

  OPT_IN_FILES = {
    "model" => "model.baked.json",
    "slots" => "slots.baked.json",
    "trace" => "trace.json",
  }

  def self.run(sheets : Hash(String, String), model : JSON::Any) : Run
    parsed = sheets.map { |file, source| Parser.parse(source, file) }
    domain = Model.from_json(model)
    trace = Trace.new
    Baker.new(parsed, domain, trace).run

    Run.new(domain, trace, parsed.size)
  end

  def self.bake(sheets : Hash(String, String), model : JSON::Any, emit : Set(String) = Set(String).new) : Hash(String, JSON::Any)
    run(sheets, model).files(emit)
  end
end
