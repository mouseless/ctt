module Bake::Filters
  # Why a check failed, as an expectation against what the member has. Values
  # are kept apart from the words, so output can set them off.
  class Miss
    getter segments = [] of {String, Bool}

    def text(part : String) : self
      @segments << {part, false}

      self
    end

    def value(part : String) : self
      @segments << {part, true}

      self
    end

    def to_s(io : IO) : Nil
      segments.each { |part, _| io << part }
    end
  end
end
