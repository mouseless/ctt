module Ctt::Selectors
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
