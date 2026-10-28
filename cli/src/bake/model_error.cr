require "./error"

module Bake
  class ModelError < Error
    def initialize(file : String, problem : String)
      super("#{file}: error: #{problem}")
    end
  end
end
