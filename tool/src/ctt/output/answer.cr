module Ctt::Output
  record Question,
    rule_kind : String,
    selector : String,
    id : Bool = false,
    misses : Bool = false,
    misses_selector : String? = nil do
    def location : Position?
      return nil if id

      rest, _, column = selector.rpartition(':')
      file, _, line = rest.rpartition(':')
      return nil if file.empty?

      line.to_i?.try { |row| column.to_i?.try { |col| Position.new(file, row, col) } }
    end
  end

  record MissLine, rule : Syntax::Rule, order : String, paths : Array(Int32), miss : Selectors::Miss, rank : Int32

  alias Line = Transforming::HistoryLine | MissLine

  record NameAnswer,
    name : String,
    has : Bool,
    rules : Int32?,
    lines : Array(Line),
    edited : Bool = false,
    declared : Bool = true,
    inherited_from : Trees::Node? = nil,
    from_config : Bool = false,
    attachments : Array(AttachmentAnswer)? = nil

  record AttachmentAnswer, source : Trees::Node, lines : Array(Line)

  record NodeAnswer, node : Trees::Node, names : Array(NameAnswer), explained : Bool = false

  record Entry, node : Trees::Node, attribute_key : String, key : String

  record Unreached, node_type : String? = nil, attribute : String? = nil

  record Answer,
    question : Question,
    nodes : Array(NodeAnswer),
    hint : Diagnostics::NextStep? = nil,
    stopped : Int32? = nil,
    unreached : Unreached? = nil
end
