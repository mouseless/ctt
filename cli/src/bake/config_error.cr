require "./error"

module Bake
  class ConfigError < Error
    def initialize(file : String, problem : String)
      super("#{file}: error: #{problem}")
    end
  end
end
