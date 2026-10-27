require "json"
require "./bake/*"

module Bake
  VERSION = "0.1.0"

  def self.bake(sheet : String, model : JSON::Any) : JSON::Any
    raise NotImplementedError.new("Bake.bake")
  end
end
