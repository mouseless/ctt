module Bake::Baking
  enum Action
    Add
    Remove
    Set
    # A member's own field, `name` here the field's.
    Field
  end

  # One declaration of one rule, placed by its order: `name` is the
  # annotation as written into the model, `multiple` whether adding it
  # appends, `targets` the kinds it may sit on (any when empty), `parent` the
  # add a block's set belongs to, `key` what steps sort by.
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
    # Each annotation's non-nullable properties, which must be set by the end.
    getter required : Hash(String, Array(String))

    def initialize(@steps : Array(Step), @rules : Array(TracedRule), @warnings : Array(Diagnostics::Diagnostic),
                   @required : Hash(String, Array(String)) = {} of String => Array(String))
    end

    # Each step sees what earlier ones did. The trace is recorded only when
    # asked, for --why and --why-not.
    def run(model : Domain::Model, traced : Bool = false) : Result
      trace = Trace.new(rules, traced)
      model.members.each { |member| trace.start(member) }
      index = MemberIndex.new(model.members)
      placed = {} of Int32 => Array({Domain::Member, Domain::Annotation})
      origins = {} of UInt64 => Position
      steps.each do |step|
        trace.snapshot(step, model.members)
        if parent = step.parent
          placed[parent]?.try(&.each { |member, entry| set(step, member, entry, trace) })
        elsif step.action.field?
          index.candidates(step.rule).each { |member| member.set_field(step.name, step.value.not_nil!) if step.rule.matches?(member) }
        elsif step.action.set?
          index.annotated_with(step.name_id).each { |member| set(step, member, nil, trace) if step.rule.matches?(member) }
        else
          index.candidates(step.rule).each { |member| build(step, member, trace, index, placed, origins) if step.rule.matches?(member) }
        end
      end

      check_required(model, origins)

      Result.new(model, trace)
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
      if step.action.add?
        return unless step.targets.empty? || step.targets.includes?(member.kind_id)

        entry = member.add(step.name, step.multiple)
        index.annotated(member, step.name_id)
        (placed[step.sequence] ||= [] of {Domain::Member, Domain::Annotation}) << {member, entry}
        origins[entry.properties.object_id] = step.rule.position
      else
        member.remove(step.name) { |entry| step.picks?(entry) }
        index.unannotated(member, step.name_id) unless member.annotated?(step.name_id)
      end

      return unless trace.recording?

      verb = Compiler::VERBS[step.declaration.property]
      trace.log(member, TraceEntry.new(verb, step.subject, step.rule, step.order, paths(step, member), nil, step.multiple))
    end

    # A property set on an annotation: the very one an `add` block's add
    # placed, or the instances of the one a rule's `::name` edits.
    private def set(step : Step, member : Domain::Member, entry : Domain::Annotation?, trace : Trace) : Nil
      property = step.property.not_nil!
      value = step.value.not_nil!
      return unless entry ? member.set(entry, property, value) : member.set(step.name, property, value) { |found| step.picks?(found) }
      return unless trace.recording?

      subject = "#{step.subject}.#{property}"
      trace.log(member, TraceEntry.new(Trace::SET, subject, step.rule, step.order, paths(step, member), step.declaration.value.to_json_any.to_json, step.multiple))
    end

    private def paths(step : Step, member : Domain::Member) : Array(Int32)
      step.rule.selectors.each_index.select { |at| step.rule.selectors[at].matches?(member) }.to_a
    end
  end
end
