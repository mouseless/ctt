require "json"
require "./bake/*"

module Bake
  VERSION = "0.1.0"

  OPT_IN_FILES = {
    "model" => "model.baked.json",
    "slots" => "slots.baked.json",
    "trace" => "trace.json",
  }

  def self.bake(sheets : Hash(String, String), model : JSON::Any, emit : Set(String) = Set(String).new) : Hash(String, JSON::Any)
    raise NotImplementedError.new("Bake.bake")
  end
end
