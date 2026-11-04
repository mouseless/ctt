module Bake::Output
  # What inspect is asked: the target block a selector belongs to (nil for a
  # rule's location), the selector or, when `id`, a full id, the property of
  # its pseudo-element's annotation, and whether misses join the hits.
  record Question, target : String?, selector : String, property : String? = nil, id : Bool = false, misses : Bool = false

  # A hit: a change to the member that still stands, or is overridden (struck
  # in text).
  record HistoryLine, standing : Bool, entry : Baking::TraceEntry

  # A rule that missed the member, judged as the member was when it ran:
  # `paths` are the selectors of its list the line is about, `rank` where the
  # rule ran.
  record MissLine, rule : Syntax::Rule, order : String, paths : Array(Int32), miss : Filters::Miss, rank : Int32

  alias Line = HistoryLine | MissLine

  # One name: whether the member has it when the run ends, how many rules add
  # or set it (counted only when misses are asked for), and its lines, newest
  # first. `edited` says rules edit it, a property or a field, rather than add
  # it.
  record NameAnswer, name : String, has : Bool, rules : Int32?, lines : Array(Line), edited : Bool = false

  record MemberAnswer, member : Domain::Member, names : Array(NameAnswer)

  # `hint` is a next step when nothing matched; `stopped` the limit of lines
  # the answer stopped at, leaving the rest out.
  record Answer, question : Question, members : Array(MemberAnswer), hint : Diagnostics::NextStep? = nil, stopped : Int32? = nil
end
