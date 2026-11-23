module Ctt::Output
  record Question, target : String, selector : String, id : Bool = false, misses : Bool = false,
    misses_selector : String? = nil do
    def location : Position?
      return nil if id

      rest, _, column = selector.rpartition(':')
      file, _, line = rest.rpartition(':')
      return nil if file.empty?

      line.to_i?.try { |row| column.to_i?.try { |col| Position.new(file, row, col) } }
    end
  end

  record HistoryLine, standing : Bool, entry : Transforming::TraceEntry

  record MissLine, rule : Syntax::Rule, order : String, paths : Array(Int32), miss : Selectors::Miss, rank : Int32

  alias Line = HistoryLine | MissLine

  record NameAnswer, name : String, has : Bool, rules : Int32?, lines : Array(Line), edited : Bool = false,
    declared : Bool = true, inherited_from : Domain::Node? = nil, from_config : Bool = false

  record NodeAnswer, node : Domain::Node, names : Array(NameAnswer), explained : Bool = false

  record Entry, node : Domain::Node, field : String, key : String

  record Unreached, node_type : String? = nil, attribute : String? = nil

  record Answer, question : Question, nodes : Array(NodeAnswer), hint : Diagnostics::NextStep? = nil,
    stopped : Int32? = nil, unreached : Unreached? = nil
end
