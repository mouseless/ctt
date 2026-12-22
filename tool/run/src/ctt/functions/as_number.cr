module Ctt::Functions
  struct AsNumber
    WRITTEN = /\A-?(?:0|[1-9]\d*)(?:\.\d+)?\z/
    READ_AS = "a text written as a number"

    def read_as : String?
      READ_AS
    end

    def converted(item : Trees::Value, context : Context) : Trees::Value?
      case raw = item.raw
      when Int64, Float64 then item
      when String         then Syntax::Value.number(raw) if raw.matches?(WRITTEN)
      end
    end
  end
end
