module Ctt::Functions
  struct AsString
    def converted(item : Trees::Value) : Trees::Value?
      case raw = item.raw
      when String      then item
      when Bool, Int64 then Trees::Value.new(raw.to_s)
      when Float64     then Trees::Value.new(raw == raw.trunc ? raw.to_i64.to_s : raw.to_s)
      end
    end
  end
end
