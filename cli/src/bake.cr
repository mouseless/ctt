require "json"
require "./bake/**"

module Bake
  VERSION = "0.1.0"

  OPT_IN_FILES = {
    "model" => "model.baked.json",
    "slots" => "slots.baked.json",
    "trace" => "trace.json",
  }

  def self.run(bundle : Loading::Bundle, domain : Domain::Model, settings : Loading::Settings, emit : Set(String) = Set(String).new) : Baking::Run
    layers = Baking::Layers.new(bundle.layers)
    trace = Baking::Trace.new
    Baking::Baker.new(bundle, domain, trace, layers, settings.orders).run

    Baking::Run.new(domain, trace, bundle.sheet_count, settings.emit | emit, settings.output, layers.warnings)
  end
end
