require "json"
require "./bake/*"

module Bake
  VERSION = "0.1.0"

  OPT_IN_FILES = {
    "model" => "model.baked.json",
    "slots" => "slots.baked.json",
    "trace" => "trace.json",
  }

  def self.run(bundle : Bundle, domain : Model, emit : Set(String), output : Path) : Run
    trace = Trace.new
    Baker.new(bundle, domain, trace).run

    Run.new(domain, trace, bundle.sheet_count, emit, output)
  end
end
