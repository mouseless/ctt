module Ctt::Transforming
  class OrderWarnings
    CODE    = "reads-later"
    VERBS   = {Action::Mark => "marks", Action::Child => "builds"}
    UNMARKS = "unmarks"

    record Read, position : Position, text : String, id : Int32
    record Unseen, sequence : Int32, at : Position, warning : Diagnostics::Diagnostic

    @editing : Hash(Int32, Array(Step))

    def initialize(@steps : Array(Step))
      @editing = @steps.group_by(&.name_id)
    end

    def warnings : Array(Diagnostics::Diagnostic)
      warned = Set({Position, Int32}).new
      warnings = [] of Unseen
      @steps.each do |step|
        (OrderWarnings.attribute_reads(step.rule) + OrderWarnings.value_reads(step.declaration.values)).each do |read|
          editors = @editing[read.id]? || next
          editor = editors.find { |edit| edit.rule != step.rule && unseen?(step, edit) }
          next unless editor && warned.add?({read.position, read.id})

          warnings << Unseen.new(step.sequence, read.position, unseen_warning(read, step, editor))
        end
      end

      in_written_order(warnings)
    end

    private def in_written_order(warnings : Array(Unseen)) : Array(Diagnostics::Diagnostic)
      warnings.sort_by { |unseen| {unseen.sequence, unseen.at.line, unseen.at.column} }.map(&.warning)
    end

    def self.attribute_reads(rule : Syntax::Rule) : Array(Read)
      rule.selectors.flat_map do |selector|
        selector.compounds.flat_map do |compound|
          compound.simple_selectors.flat_map { |simple_selector| reads(simple_selector, simple_selector, "") }
        end
      end
    end

    def self.value_reads(values : Array(Syntax::Value)) : Array(Read)
      values.flat_map do |value|
        own = if value.kind.call? && value.text == Functions::Attr::NAME
                attribute = value.args.first
                [Read.new(attribute.position, attribute.text, Domain::Names.id(attribute.text))]
              else
                [] of Read
              end

        nested = value.kind.call? || value.kind.entry? || value.kind.block?
        own + value_reads(nested ? value.args : [] of Syntax::Value)
      end
    end

    private def self.reads(
      simple_selector : Selectors::ExtensionSelector,
      at : Selectors::SimpleSelector,
      path : String,
    ) : Array(Read)
      text = path.empty? ? ".#{simple_selector.name}" : "#{path}.#{simple_selector.name}"

      [Read.new(at.position, text, simple_selector.id)]
    end

    private def self.reads(
      simple_selector : Selectors::AttributeSelector,
      at : Selectors::SimpleSelector,
      path : String,
    ) : Array(Read)
      [Read.new(at.position, "#{path}#{simple_selector.name}", simple_selector.id)]
    end

    private def self.reads(
      simple_selector : Selectors::AttributeNodeSelector,
      at : Selectors::SimpleSelector,
      path : String,
    ) : Array(Read)
      simple_selector.simple_selectors.flat_map { |inner| reads(inner, at, "#{path}#{simple_selector.name}.") }
    end

    private def self.reads(
      simple_selector : Selectors::SimpleSelector,
      at : Selectors::SimpleSelector,
      path : String,
    ) : Array(Read)
      [] of Read
    end

    private def unseen_warning(read : Read, step : Step, editor : Step) : Diagnostics::Diagnostic
      verb = VERBS[editor.action]? || "edits"
      verb = UNMARKS if editor.action.mark? && editor.value.try { |value| value.raw.nil? || value.raw == false }
      advice = if editor.key == step.key
                 "later at the same order; give one of them an order to say which runs first"
               else
                 "after this build, in the configure phase; build it in a later tier"
               end

      text = "reads '#{read.text}', which #{editor.rule.position} #{verb} #{advice}"

      Diagnostics::Diagnostic.at(read.position, Diagnostics::Diagnostic::SEVERITY_WARNING, text, code: CODE)
    end

    private def unseen?(reader : Step, editor : Step) : Bool
      return editor.sequence > reader.sequence if editor.key == reader.key

      reader.build && !editor.build && !reader.tier.nil? && reader.tier == editor.tier
    end
  end
end
