module Ctt::Transforming
  record HistoryRule,
    rule : Syntax::Rule,
    orders : Array(String),
    changing : Bool = false,
    kind : Syntax::RulesKind = Syntax::RulesKind::Source
end
