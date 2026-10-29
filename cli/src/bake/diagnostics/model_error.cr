require "../error"

module Bake::Diagnostics
  class ModelError < Error
    def initialize(file : String, problem : String, hint : String? = nil)
      super(Diagnostic.new(file, nil, nil, Diagnostic::ERROR, problem, hint))
    end
  end
end
