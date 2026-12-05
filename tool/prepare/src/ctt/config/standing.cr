module Ctt::Config
  def self.standing(items : Array(T), & : T -> Syntax::Setting | Syntax::CustomAttribute) : Array(T) forall T
    plain = items.map { |item| yield item }.reject(&.default).map(&.name).to_set
    defaulted = Set(String).new

    items.select do |item|
      syntax = yield item
      next true unless syntax.default

      !plain.includes?(syntax.name) && defaulted.add?(syntax.name)
    end
  end
end
