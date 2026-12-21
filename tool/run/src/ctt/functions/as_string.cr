module Ctt::Functions
  struct AsString
    def converted(item : Trees::Value) : Trees::Value?
      case raw = item.raw
      when String      then item
      when Bool, Int64 then Trees::Value.new(raw.to_s)
      when Float64     then Trees::Value.new(raw == raw.trunc ? raw.to_i64.to_s : plain(raw))
      end
    end

    private def plain(raw : Float64) : String
      text = raw.to_s
      at = text.index('e') || return text

      digits = text[0...at].lchop('-').delete('.').rstrip('0')
      point = text[at + 1..].to_i + 1
      body = if point <= 0
               "0.#{"0" * -point}#{digits}"
             elsif point >= digits.size
               digits + "0" * (point - digits.size)
             else
               "#{digits[0, point]}.#{digits[point..]}"
             end

      raw < 0 ? "-#{body}" : body
    end
  end
end
