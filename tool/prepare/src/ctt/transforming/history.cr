module Ctt::Transforming
  record HistoryRule, rule : Syntax::Rule, order : String, changing : Bool = false
end
