require "../error"

module Bake::Diagnostics
  class ModelError < Error
    def initialize(file : String, problem : String)
      super(Diagnostic.new(file, nil, nil, Diagnostic::ERROR, problem))
    end
  end
end
