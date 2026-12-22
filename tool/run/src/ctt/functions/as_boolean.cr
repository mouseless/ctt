module Ctt::Functions
  struct AsBoolean
    def read_as : String?
      Ctt::Wording.listed(Syntax::Value::BOOLEANS.keys.map(&.inspect), "or")
    end

    def converted(item : Trees::Value, context : Context) : Trees::Value?
      case raw = item.raw
      when Bool   then item
      when String then Syntax::Value::BOOLEANS[raw]?.try { |found| Trees::Value.new(found) }
      end
    end
  end
end
