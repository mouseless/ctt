module Bake
  class Error < Exception
    getter diagnostic : Diagnostics::Diagnostic

    def initialize(@diagnostic : Diagnostics::Diagnostic)
      super(diagnostic.to_s)
    end
  end
end
