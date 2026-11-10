module Bake::Baking
  # One change to a node; `paths` are the selectors of the rule's list that
  # matched it when the change was made.
  # `value` is a property's value as JSON, from a sheet or the tree;
  # `multiple` says the annotation keeps every add, `instance` which of its
  # instances the change is on; `rank` is the step that made the change, -1
  # for the tree. `unchanged` is a hit that changed nothing: a removal with
  # nothing to remove.
  record TraceEntry, verb : String, subject : String, rule : Syntax::Rule?, order : String?, paths : Array(Int32),
    value : String?,
    multiple : Bool = false, rank : Int32 = -1, instance : UInt64? = nil, unchanged : Bool = false
  # `order` is the rule's own, by its first declaration; `configure` where
  # its property edits sit. `changing` says whether it matches can change
  # during the run: its selectors read annotations or attributes, or it
  # edits an annotation.
  record TracedRule, rule : Syntax::Rule, order : String, configure : String, changing : Bool = false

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
      @snapshots = Set({Position, Bool}).new
      @misses = {} of {Position, Bool, Int32} => Array({Int32, Filters::Miss})
      @lacking = {} of {Position, Int32} => Filters::Miss
      @ranks = {} of {Position, Bool} => Int32
      @rank = -1
    end

    # The step about to run, `rank` in the program: what the entries it logs
    # and the rule's misses sort by.
    def reach(step : Step, rank : Int32) : Nil
      return unless recording?

      @rank = rank
      @ranks[{step.rule.position, step.action.edit?}] ||= rank
    end

    # Where the rule first ran in the build or configure phase; -1 if never.
    def rank(rule : Syntax::Rule, configure : Bool) : Int32
      @ranks[{rule.position, configure}]? || -1
    end

    # Before a changing rule's first step in each phase, each watched
    # node's misses as they are then, and for an edit, whether it still
    # lacks the annotation: misses answer from these, not the final tree.
    # Nodes are keyed by index, the same in the run and its replay.
    def snapshot(step : Step) : Nil
      configure = step.action.edit?
      at = step.rule.position
      return if @watched.empty? || !@changing.includes?(at) || !@snapshots.add?({at, configure})

      edited = Filters::AnnotationFilter.new(step.subject, at) if configure && step.parent.nil?
      @watched.each do |node|
        @misses[{at, configure, node.index}] = step.rule.misses(node)
        @lacking[{at, node.index}] = edited.failure(node) if edited && !edited.matches?(node)
      end
    end

    # The rule's misses when it ran, in the build or configure phase; nil
    # when nothing was recorded, since the final tree gives the same.
    def misses(rule : Syntax::Rule, configure : Bool, node : Domain::Node) : Array({Int32, Filters::Miss})?
      @misses[{rule.position, configure, node.index}]?
    end

    # Why an edit's node had no annotation to configure when it ran; the
    # block answers from the final tree when nothing was recorded.
    def lacking(rule : Syntax::Rule, node : Domain::Node, & : -> Filters::Miss?) : Filters::Miss?
      return yield unless @snapshots.includes?({rule.position, true})

      @lacking[{rule.position, node.index}]?
    end

    def start(node : Domain::Node) : Nil
      return unless recording?

      node.annotations.each do |entry|
        name = Domain::Naming.kebab(entry.name)
        multiple = node.multiple?(entry.name)
        instance = entry.properties.object_id
        log(node, TraceEntry.new(FROM_TREE, name, nil, nil, [] of Int32, nil, multiple, instance: instance))
        entry.properties.each do |property, value|
          subject = "#{name}.#{Domain::Naming.kebab(property)}"
          log(
            node,
            TraceEntry.new(FROM_TREE, subject, nil, nil, [] of Int32, value.to_json, multiple, instance: instance),
          )
        end
      end
    end

    # The tree's value of a field, logged the first time a rule changes it.
    def start_field(node : Domain::Node, name : String, value : JSON::Any) : Nil
      return if entries(node).any?(&.subject.==(name))

      log(node, TraceEntry.new(FROM_TREE, name, nil, nil, [] of Int32, value.to_json))
    end

    def log(node : Domain::Node, entry : TraceEntry) : Nil
      (@entries[node] ||= [] of TraceEntry) << (entry.rule ? entry.copy_with(rank: @rank) : entry)
    end

    def entries(node : Domain::Node) : Array(TraceEntry)
      @entries[node]? || [] of TraceEntry
    end
  end
end
