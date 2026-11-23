module Ctt::Output
  # What inspect is asked: the target block a selector belongs to (nil for a
  # rule's location), the selector, its `::x` the attribute asked about, or,
  # when `id`, a ref ID, and whether misses join the hits.
  record Question, target : String, selector : String, id : Bool = false, misses : Bool = false,
    misses_selector : String? = nil do
    # `file:line:column`, a rule's location: what a selector, whose node
    # types start with a letter, never ends with. Never one with `id`.
    def location : Position?
      return nil if id

      rest, _, column = selector.rpartition(':')
      file, _, line = rest.rpartition(':')
      return nil if file.empty?

      line.to_i?.try { |row| column.to_i?.try { |col| Position.new(file, row, col) } }
    end
  end

  # A hit: a change to the node that still stands, or is overridden (struck
  # in text).
  record HistoryLine, standing : Bool, entry : Transforming::TraceEntry

  # A rule that missed the node, judged as the node was when it ran:
  # `paths` are the selectors of its list the line is about, `rank` where the
  # rule ran.
  record MissLine, rule : Syntax::Rule, order : String, paths : Array(Int32), miss : Selectors::Miss, rank : Int32

  alias Line = HistoryLine | MissLine

  # One name: whether the node has it when the run ends, how many rules add
  # or set it (counted only when misses are asked for), and its lines, newest
  # first. `edited` says rules edit it, a property or a field, rather than add
  # it; `declared`, that the node's type has it.
  record NameAnswer, name : String, has : Bool, rules : Int32?, lines : Array(Line), edited : Bool = false,
    declared : Bool = true

  record NodeAnswer, node : Domain::Node, names : Array(NameAnswer), explained : Bool = false

  # A hash's entry a selector names: its node, the hash's field and its key.
  record Entry, node : Domain::Node, field : String, key : String

  # `hint` is a next step when nothing matched; `stopped` the limit of lines
  # the answer stopped at, leaving the rest out.
  record Answer, question : Question, nodes : Array(NodeAnswer), hint : Diagnostics::NextStep? = nil,
    stopped : Int32? = nil
end
