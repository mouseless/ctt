module Bake::Output
  # What --why and --why-not answer, as data, before any layout: `AnswerText`
  # renders it as text.
  #
  # A history line still stands, or is overridden (struck in text).
  record HistoryLine, standing : Bool, entry : Baking::TraceEntry

  # A value's history, newest first.
  record ValueHistory, name : String, lines : Array(HistoryLine)

  # A rule that misses: `paths` are the selectors of its list the line is
  # about.
  record MissLine, rule : Syntax::Rule, order : String, paths : Array(Int32), miss : Filters::Miss

  # The misses for one name; `rules` counts the rules that add or set it.
  # `removal` is the rule that took the annotation off when every adding
  # rule hit.
  record NameMisses, name : String, rules : Int32, misses : Array(MissLine), removal : Baking::TraceEntry? = nil

  # One member's answer: its `values` for why, its `names` for why-not.
  record MemberAnswer, member : Domain::Member, values : Array(ValueHistory), names : Array(NameMisses)

  # `target` is what was asked about, a selector, or a full id when `id`;
  # `name` the name asked about, nil for every value, or every miss. `hint` is
  # a next step when nothing matched.
  record Answer, question : String, target : String, id : Bool, name : String?, members : Array(MemberAnswer),
    hint : Diagnostics::NextStep? = nil
end
