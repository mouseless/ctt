module Bake::Baking
  enum Action
    Add
    Remove
    Edit
    # A node's own field, `name` here the field's.
    Field
    # A mark, a field given in the build phase.
    Mark
    # A child node in a single attribute, built, renewed or cleared.
    Child
  end

  # One declaration of one rule, placed by its order: `name` is the
  # annotation as written into the tree, `multiple` whether adding it
  # appends, `targets` the kinds it may sit on (any when empty), `parent` the
  # add a block's edit belongs to, `key` what steps sort by. An `auto` step
  # has no value: it's resolved per node when it runs. `via` is the child
  # node a block's declaration edits, by its attribute on the rule's node.
  record Step, rule : Syntax::Rule, declaration : Syntax::Declaration, action : Action, name : String, name_id : Int32,
    multiple : Bool, targets : Array(Int32), property : String?, value : JSON::Any?, parent : Int32?, key : Int64,
    order : String, tier : String?, sequence : Int32, part : Syntax::PseudoElement? = nil, auto : Bool = false,
    via : String? = nil do
    # The annotation as sheets and answers write it: `ui-route`.
    def subject : String
      Domain::Naming.kebab(name)
    end

    # Whether the step works on this instance: an edit's `::name(filters)`
    # picks some, anything else takes all.
    def picks?(entry : Domain::Annotation) : Bool
      part.try(&.picks?(entry.properties)) != false
    end
  end

  # The sheets, checked and sorted: run on a tree, it needs nothing else.
  class Program
    getter steps : Array(Step)
    getter rules : Array(TracedRule)
    getter warnings : Array(Diagnostics::Diagnostic)
    # Each annotation's non-nullable properties, which must have a value by the end.
    getter required : Hash(String, Array(String))

    def initialize(
      @steps : Array(Step),
      @rules : Array(TracedRule),
      @warnings : Array(Diagnostics::Diagnostic),
      @required : Hash(String, Array(String)) = {} of String => Array(String),
    )
    end

    # Each step sees what earlier ones did. The trace is recorded only when
    # asked, for inspect, which then keeps a copy of the tree as it was, to
    # replay for misses.
    def run(tree : Domain::Tree, traced : Bool = false) : Result
      before = tree.copy if traced
      trace = Trace.new(rules, traced)
      execute(tree, trace)

      Result.new(tree, trace, before.try { |copy| Replay.new(self, copy) })
    end

    # The run again on `tree`, recording how changing rules found the
    # nodes at `indexes` when each ran.
    def replay(tree : Domain::Tree, indexes : Array(Int32)) : Trace
      trace = Trace.new(rules, false, indexes.compact_map { |index| tree.nodes[index]? })
      execute(tree, trace)

      trace
    end

    private def execute(tree : Domain::Tree, trace : Trace) : Nil
      tree.nodes.each { |node| trace.start(node) }
      index = NodeIndex.new(tree.nodes)
      placed = {} of Int32 => Array({Domain::Node, Domain::Annotation})
      origins = {} of UInt64 => Position
      requested = {} of {Domain::Node, String} => Position
      steps.each_with_index do |step, rank|
        trace.reach(step, rank)
        trace.snapshot(step)
        if parent = step.parent
          placed[parent]?.try(&.each { |node, entry| edit(step, node, entry, trace) })
        elsif step.action.child?
          index.candidates(step.rule).each do |node|
            build_child(step, node, tree, index, trace) if step.rule.matches?(node)
          end
        elsif step.action.field? || step.action.mark?
          index.candidates(step.rule).each do |node|
            next unless step.rule.matches?(node)

            target = step.via.try { |attribute| node.child(attribute) || next } || node
            edit_field(step, target, trace, requested, node)
          end
        elsif step.action.edit?
          index.annotated_with(step.name_id).each { |node| edit(step, node, nil, trace) if step.rule.matches?(node) }
        else
          index.candidates(step.rule).each do |node|
            build(step, node, trace, index, placed, origins) if step.rule.matches?(node)
          end
        end
      end

      check_required(tree, origins, requested)
    end

    # Every required attribute has a value by the end, and every one an
    # `auto` asked for, each missing one reported where it's declared or
    # asked for, all at once; every annotation has its non-nullable
    # properties, a missing one failing where the annotation came from, the
    # rule or the tree.
    private def check_required(
      tree : Domain::Tree,
      origins : Hash(UInt64, Position),
      requested : Hash({Domain::Node, String}, Position),
    ) : Nil
      errors = [] of Error
      tree.nodes.each do |node|
        next unless node.attached?

        node.kind.required.each do |field, at|
          errors << RequiredMissingError.new(at, node, Domain::Naming.kebab(field)) unless node.field(field)
        end
      end

      requested.each do |(node, field), at|
        next unless node.attached?

        errors << RequiredMissingError.new(at, node, Domain::Naming.kebab(field)) unless node.field(field)
      end

      raise errors.first if errors.size == 1
      raise Errors.new(errors) unless errors.empty?

      tree.nodes.each do |node|
        node.annotations.each do |entry|
          properties = required[entry.name]? || next
          missing = properties.find { |property| !entry.properties.has_key?(Domain::Naming.camel(property)) } || next

          raise MissingPropertyError.new(
            origins[entry.properties.object_id]? || tree.source,
            node,
            Domain::Naming.kebab(entry.name),
            missing,
          )
        end
      end
    end

    private def build(
      step : Step,
      node : Domain::Node,
      trace : Trace,
      index : NodeIndex,
      placed : Hash(Int32, Array({Domain::Node, Domain::Annotation})),
      origins : Hash(UInt64, Position),
    ) : Nil
      unchanged = false
      if step.action.add?
        return unless step.targets.empty? || step.targets.includes?(node.kind_id)

        entry = node.add(step.name, step.multiple)
        index.annotated(node, step.name_id)
        (placed[step.sequence] ||= [] of {Domain::Node, Domain::Annotation}) << {node, entry}
        origins[entry.properties.object_id] = step.rule.position
      else
        unchanged = node.remove(step.name) { |entry| step.picks?(entry) }.empty?
        index.unannotated(node, step.name_id) unless node.annotated?(step.name_id)
      end

      return unless trace.recording?

      verb = Compiler::VERBS[step.declaration.property]
      trace.log(
        node,
        TraceEntry.new(
          verb,
          step.subject,
          step.rule,
          step.order,
          paths(step, node),
          nil,
          step.multiple,
          unchanged: unchanged,
        ),
      )
    end

    # A property edited on an annotation: the very one an `add` block's add
    # placed, or the instances of the one a rule's `::name` edits.
    private def edit(step : Step, node : Domain::Node, entry : Domain::Annotation?, trace : Trace) : Nil
      property = step.property.not_nil!
      value = step.value.not_nil!
      instances = if entry
                    node.edit(entry, property, value) ? [entry] : [] of Domain::Annotation
                  else
                    node.edit(step.name, property, value) { |found| step.picks?(found) }
                  end
      return unless trace.recording?

      subject = "#{step.subject}.#{property}"
      text = step.declaration.value.to_json_any.to_json
      instances.each do |instance|
        trace.log(
          node,
          TraceEntry.new(
            Trace::EDITED,
            subject,
            step.rule,
            step.order,
            paths(step, node),
            text,
            step.multiple,
            instance: instance.properties.object_id,
          ),
        )
      end
    end

    # A node's own field; `none` sets it to null. The first change to a
    # field the tree gave logs the tree's value under it. A node whose kind
    # doesn't declare the field is skipped: only a rule naming no kind finds
    # one, as one naming a kind is checked when it compiles.
    private def edit_field(
      step : Step,
      node : Domain::Node,
      trace : Trace,
      requested : Hash({Domain::Node, String}, Position),
      matched : Domain::Node = node,
    ) : Nil
      field = node.kind.field(step.name) || return
      value = step.auto ? auto(step, node, field, requested) : step.value.not_nil!
      return unchanged(step, node, trace, matched) unless value

      requested.delete({node, field}) if value.raw.nil?
      if trace.recording?
        before = node.field(step.name)
        trace.start_field(node, step.name, before) if before
      end

      node.edit_field(step.name, value)
      return unless trace.recording?

      trace.log(
        node,
        TraceEntry.new(verb(step, value), step.name, step.rule, step.order, paths(step, matched), value.to_json),
      )
    end

    # An `auto` that gave nothing: a hit that changed nothing.
    private def unchanged(step : Step, node : Domain::Node, trace : Trace, matched : Domain::Node = node) : Nil
      return unless trace.recording?

      entry = TraceEntry.new(
        verb(step, nil),
        step.name,
        step.rule,
        step.order,
        paths(step, matched),
        nil,
        unchanged: true,
      )
      trace.log(node, entry)
    end

    # A child node in a single attribute: `auto` builds it unless it's
    # there, a block renews it, a fresh node its declarations then
    # configure, and `none` clears it.
    private def build_child(
      step : Step,
      node : Domain::Node,
      tree : Domain::Tree,
      index : NodeIndex,
      trace : Trace,
    ) : Nil
      field = node.kind.field(step.name) || return
      kind = tree.schema.try(&.kinds[node.kind.nodes[field]? || return]?) || return
      existing = node.child(step.name)
      return unchanged(step, node, trace) if step.auto && existing
      return unchanged(step, node, trace) if step.value.try(&.raw.nil?) && !existing

      if existing
        tree.detach(existing)
        index.remove(existing)
      end

      built = tree.build(kind, node, field) unless step.value.try(&.raw.nil?)
      built.try { |child| index.add(child) }
      return unless trace.recording?

      verb = built ? Output::Explainer::ADDED : Output::Explainer::REMOVED
      trace.log(node, TraceEntry.new(verb, step.name, step.rule, step.order, paths(step, node), nil))
    end

    # `auto` gives a value only to a node lacking one: its default, or none,
    # asking a later rule for one, so an optional attribute is required unless
    # a `none` follows; a required one already is.
    private def auto(
      step : Step,
      node : Domain::Node,
      field : String,
      requested : Hash({Domain::Node, String}, Position),
    ) : JSON::Any?
      return nil if node.field(step.name)

      node.kind.defaults[field]?.try { |default| return JSON.parse(default.to_json) }
      requested[{node, field}] ||= step.declaration.position unless node.kind.required.has_key?(field)

      nil
    end

    # A mark's `true` adds it, and `false` or `none` removes it; any other
    # value is an edit, as on a field. An `auto` that changed nothing, a
    # nil value, is an add on a mark or a child node.
    private def verb(step : Step, value : JSON::Any?) : String
      return Trace::EDITED unless step.action.mark? || step.action.child?
      return Output::Explainer::ADDED unless value

      case value.raw
      when true       then Output::Explainer::ADDED
      when false, nil then Output::Explainer::REMOVED
      else                 Trace::EDITED
      end
    end

    private def paths(step : Step, node : Domain::Node) : Array(Int32)
      step.rule.selectors.each_index.select { |at| step.rule.selectors[at].matches?(node) }.to_a
    end
  end
end
