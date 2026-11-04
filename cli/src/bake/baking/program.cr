module Bake::Baking
  enum Action
    Add
    Remove
    Edit
    # A member's own field, `name` here the field's.
    Field
  end

  # One declaration of one rule, placed by its order: `name` is the
  # annotation as written into the model, `multiple` whether adding it
  # appends, `targets` the kinds it may sit on (any when empty), `parent` the
  # add a block's edit belongs to, `key` what steps sort by.
  record Step, rule : Syntax::Rule, declaration : Syntax::Declaration, action : Action, name : String, name_id : Int32,
    multiple : Bool, targets : Array(Int32), property : String?, value : JSON::Any?, parent : Int32?, key : Int64, order : String,
    tier : String?, sequence : Int32, part : Syntax::PseudoElement? = nil do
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

  # The sheets, checked and sorted: run on a model, it needs nothing else.
  class Program
    getter steps : Array(Step)
    getter rules : Array(TracedRule)
    getter warnings : Array(Diagnostics::Diagnostic)
    # Each annotation's non-nullable properties, which must have a value by the end.
    getter required : Hash(String, Array(String))

    def initialize(@steps : Array(Step), @rules : Array(TracedRule), @warnings : Array(Diagnostics::Diagnostic),
                   @required : Hash(String, Array(String)) = {} of String => Array(String))
    end

    # Each step sees what earlier ones did. The trace is recorded only when
    # asked, for inspect, which then keeps a copy of the model as it was, to
    # replay for misses.
    def run(model : Domain::Model, traced : Bool = false) : Result
      before = model.copy if traced
      trace = Trace.new(rules, traced)
      execute(model, trace)

      Result.new(model, trace, before.try { |copy| Replay.new(self, copy) })
    end

    # The run again on `model`, recording how changing rules found the
    # members at `indexes` when each ran.
    def replay(model : Domain::Model, indexes : Array(Int32)) : Trace
      trace = Trace.new(rules, false, indexes.map { |index| model.members[index] })
      execute(model, trace)

      trace
    end

    private def execute(model : Domain::Model, trace : Trace) : Nil
      model.members.each { |member| trace.start(member) }
      index = MemberIndex.new(model.members)
      placed = {} of Int32 => Array({Domain::Member, Domain::Annotation})
      origins = {} of UInt64 => Position
      steps.each_with_index do |step, rank|
        trace.reach(step, rank)
        trace.snapshot(step)
        if parent = step.parent
          placed[parent]?.try(&.each { |member, entry| edit(step, member, entry, trace) })
        elsif step.action.field?
          index.candidates(step.rule).each { |member| edit_field(step, member, trace) if step.rule.matches?(member) }
        elsif step.action.edit?
          index.annotated_with(step.name_id).each { |member| edit(step, member, nil, trace) if step.rule.matches?(member) }
        else
          index.candidates(step.rule).each { |member| build(step, member, trace, index, placed, origins) if step.rule.matches?(member) }
        end
      end

      check_required(model, origins)
    end

    # Every annotation has its non-nullable properties by the end; a missing
    # one fails where the annotation came from, the rule or the model.
    private def check_required(model : Domain::Model, origins : Hash(UInt64, Position)) : Nil
      model.members.each do |member|
        member.annotations.each do |entry|
          missing = (required[entry.name]? || next).find { |property| !entry.properties.has_key?(Domain::Naming.camel(property)) } || next

          raise MissingPropertyError.new(origins[entry.properties.object_id]? || model.source, member, Domain::Naming.kebab(entry.name), missing)
        end
      end
    end

    private def build(step : Step, member : Domain::Member, trace : Trace, index : MemberIndex,
                      placed : Hash(Int32, Array({Domain::Member, Domain::Annotation})), origins : Hash(UInt64, Position)) : Nil
      unchanged = false
      if step.action.add?
        return unless step.targets.empty? || step.targets.includes?(member.kind_id)

        entry = member.add(step.name, step.multiple)
        index.annotated(member, step.name_id)
        (placed[step.sequence] ||= [] of {Domain::Member, Domain::Annotation}) << {member, entry}
        origins[entry.properties.object_id] = step.rule.position
      else
        unchanged = member.remove(step.name) { |entry| step.picks?(entry) }.empty?
        index.unannotated(member, step.name_id) unless member.annotated?(step.name_id)
      end

      return unless trace.recording?

      verb = Compiler::VERBS[step.declaration.property]
      trace.log(member, TraceEntry.new(verb, step.subject, step.rule, step.order, paths(step, member), nil, step.multiple, unchanged: unchanged))
    end

    # A property edited on an annotation: the very one an `add` block's add
    # placed, or the instances of the one a rule's `::name` edits.
    private def edit(step : Step, member : Domain::Member, entry : Domain::Annotation?, trace : Trace) : Nil
      property = step.property.not_nil!
      value = step.value.not_nil!
      instances = if entry
                    member.edit(entry, property, value) ? [entry] : [] of Domain::Annotation
                  else
                    member.edit(step.name, property, value) { |found| step.picks?(found) }
                  end
      return unless trace.recording?

      subject = "#{step.subject}.#{property}"
      text = step.declaration.value.to_json_any.to_json
      instances.each do |instance|
        trace.log(member, TraceEntry.new(Trace::EDITED, subject, step.rule, step.order, paths(step, member), text, step.multiple, instance: instance.properties.object_id))
      end
    end

    # A member's own field; `none` removes it. The first change to a field
    # the model gave logs the model's value under it.
    private def edit_field(step : Step, member : Domain::Member, trace : Trace) : Nil
      value = step.value.not_nil!
      if trace.recording?
        before = member.field(step.name)
        trace.start_field(member, step.name, before) if before
      end
      member.edit_field(step.name, value)
      return unless trace.recording?

      verb = value.raw.nil? ? Compiler::VERBS[Compiler::REMOVE] : Trace::EDITED
      trace.log(member, TraceEntry.new(verb, step.name, step.rule, step.order, paths(step, member), (value.to_json unless value.raw.nil?)))
    end

    private def paths(step : Step, member : Domain::Member) : Array(Int32)
      step.rule.selectors.each_index.select { |at| step.rule.selectors[at].matches?(member) }.to_a
    end
  end
end
