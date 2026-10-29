module Bake::Baking
  # One declaration of one rule, placed by its order; `name` is what it adds
  # or removes, as written into the model.
  record Step, rule : Syntax::Rule, declaration : Syntax::Declaration, name : String, name_id : Int32, value : Int64, order : String, sequence : Int32

  # The sheets, checked and sorted: run on a model, it needs nothing else.
  class Program
    getter steps : Array(Step)
    getter rules : Array(TracedRule)
    getter warnings : Array(Diagnostics::Diagnostic)

    def initialize(@steps : Array(Step), @rules : Array(TracedRule), @warnings : Array(Diagnostics::Diagnostic))
    end

    # Each step sees what earlier ones did. The trace is recorded only when
    # asked, for --why and --why-not.
    def run(model : Domain::Model, traced : Bool = false) : Result
      trace = Trace.new(rules, traced)
      model.members.each { |member| trace.start(member) }
      index = MemberIndex.new(model.members)
      steps.each do |step|
        index.candidates(step.rule).each { |member| apply(step, member, trace, index) if step.rule.matches?(member) }
      end

      Result.new(model, trace)
    end

    private def apply(step : Step, member : Domain::Member, trace : Trace, index : MemberIndex) : Nil
      declaration = step.declaration
      if declaration.property == Compiler::ADD
        member.add(step.name)
        index.annotated(member, step.name_id)
      else
        member.remove(step.name)
        index.unannotated(member, step.name_id)
      end

      return unless trace.recording?

      paths = step.rule.selectors.each_index.select { |at| step.rule.selectors[at].matches?(member) }.to_a
      trace.log(member, TraceEntry.new(Compiler::VERBS[declaration.property], declaration.value, step.rule, step.order, paths))
    end
  end
end
