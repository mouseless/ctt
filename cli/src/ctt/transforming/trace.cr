module Ctt::Transforming
  # One change to a node; `paths` are the selectors of the rule's list that
  # matched it when the change was made. `value` is the attribute's value as
  # JSON, from a sheet or the tree; `rank` is the step that made the change,
  # -1 for the tree. `unchanged` is a hit that changed nothing: an `auto`
  # finding a value, a removal with nothing to remove.
  record TraceEntry, verb : String, subject : String, rule : Syntax::Rule?, order : String?, paths : Array(Int32),
    value : String?, rank : Int32 = -1, unchanged : Bool = false, written : String? = nil
  # `order` is the rule's own, by its first declaration. `changing` says
  # whether its matches can change during the run: its selectors read
  # attributes or child nodes.
  record TracedRule, rule : Syntax::Rule, order : String, changing : Bool = false

  # Every change per node, recorded only when `recording?`. A replay for
  # misses records instead how changing rules found the `watched` nodes as
  # they ran.
  class Trace
    FROM_TREE = "from the model"
    EDITED    = "edited"

    getter rules : Array(TracedRule)
    getter? recording : Bool

    def initialize(@rules : Array(TracedRule), @recording : Bool, @watched : Array(Domain::Node) = [] of Domain::Node)
      @entries = {} of Domain::Node => Array(TraceEntry)
      @changing = @rules.select(&.changing).map(&.rule.position).to_set.as(Set(Position))
      @snapshots = Set(Position).new
      @misses = {} of {Position, Int32} => Array({Int32, Selectors::Miss})
      @ranks = {} of Position => Int32
      @rank = -1
    end

    # The step about to run, `rank` in the program: what the entries it logs
    # and the rule's misses sort by.
    def reach(step : Step, rank : Int32) : Nil
      return unless recording?

      @rank = rank
      @ranks[step.rule.position] ||= rank
    end

    # Where the rule first ran; -1 if never.
    def rank(rule : Syntax::Rule) : Int32
      @ranks[rule.position]? || -1
    end

    # Before a changing rule's first step, each watched node's misses as
    # they are then: misses answer from these, not the final tree. Nodes are
    # keyed by index, the same in the run and its replay.
    def snapshot(step : Step) : Nil
      at = step.rule.position
      return if @watched.empty? || !@changing.includes?(at) || !@snapshots.add?(at)

      @watched.each { |node| @misses[{at, node.index}] = step.rule.misses(node) }
    end

    # The rule's misses when it ran; nil when nothing was recorded, since the
    # final tree gives the same.
    def misses(rule : Syntax::Rule, node : Domain::Node) : Array({Int32, Selectors::Miss})?
      @misses[{rule.position, node.index}]?
    end

    # The tree's value of a node's attribute, logged before the first step on
    # it, whether the step changes it or not.
    def start_field(node : Domain::Node, name : String) : Nil
      return unless recording?
      return if entries(node).any?(&.subject.==(name))

      node.field(name).try { |value| log(node, TraceEntry.new(FROM_TREE, name, nil, nil, [] of Int32, value.to_json)) }
    end

    # What a step did to a node, if recording.
    def record(node : Domain::Node, step : Step, verb : String, value : String? = nil, unchanged : Bool = false) : Nil
      return unless recording?

      entry = TraceEntry.new(verb, step.name, step.rule, step.order, step.paths(node), value, unchanged: unchanged,
        written: Trace.written(step.declaration.value))
      log(node, entry)
    end

    # A value as the sheet writes it, where it's a word or a call: `none`,
    # `empty`, `exclude("d")`; nil for a literal, shown by its JSON.
    def self.written(value : Syntax::Value) : String?
      case value.kind
      when .null?, .empty?, .call? then value.to_s
      end
    end

    def log(node : Domain::Node, entry : TraceEntry) : Nil
      (@entries[node] ||= [] of TraceEntry) << (entry.rule ? entry.copy_with(rank: @rank) : entry)
    end

    def entries(node : Domain::Node) : Array(TraceEntry)
      @entries[node]? || [] of TraceEntry
    end
  end
end
