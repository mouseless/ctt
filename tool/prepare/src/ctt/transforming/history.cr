module Ctt::Transforming
  record HistoryRule,
    rule : Syntax::Rule,
    order : String,
    changing : Bool = false,
    kind : Syntax::RulesKind = Syntax::RulesKind::Source
end
