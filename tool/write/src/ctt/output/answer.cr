module Ctt::Output
  record MissLine,
    rule : Syntax::Rule,
    order : String,
    paths : Array(Int32),
    miss : Selectors::Miss,
    rank : Int32,
    action : Transforming::Action,
    declared : Position? = nil

  alias Line = Transforming::HistoryLine | MissLine

  record NameAnswer,
    name : String,
    has : Bool,
    rules : Int32?,
    lines : Array(Line),
    declared : Bool = true,
    inherited_from : Trees::Node? = nil,
    from_config : Bool = false,
    unattached : Bool = false,
    union_kind : Attributes::UnionKind? = nil

  record NodeAnswer, node : Trees::Node, names : Array(NameAnswer), explained : Bool = false

  record Unreached, node_type : String? = nil, attribute : String? = nil

  record Answer,
    question : Diagnostics::Question,
    nodes : Array(NodeAnswer),
    hint : Diagnostics::NextStep? = nil,
    stopped : Int32? = nil,
    unreached : Unreached? = nil
end
