module Bake::Baking
  # A rule reading an attribute that's edited after it never sees the
  # value: a build when a configure in its tier sets it, since phases are
  # never written, or any rule when one in the same order slot, written
  # after it, does. Warned at the filter, naming the first such editor.
  class OrderWarnings
    CODE = "reads-later"

    def initialize(@steps : Array(Step))
    end

    def warnings : Array(Diagnostics::Diagnostic)
      warned = Set({Position, Int32}).new
      attribute_edits = @steps.select { |step| step.action.field? || step.action.mark? || step.action.function? }
      warnings = [] of Diagnostics::Diagnostic
      @steps.each do |step|
        OrderWarnings.attribute_reads(step.rule).each do |filter|
          editor = attribute_edits.find do |edit|
            edit.rule != step.rule && edit.name_id == filter.id && unseen?(step, edit)
          end
          next unless editor && warned.add?({step.rule.position, filter.id})

          warnings << unseen_warning(filter, step, editor)
        end
      end

      warnings
    end

    # The attributes a rule's selectors read: `[rank]`, `[id^="Get"]`,
    # `.entity`.
    def self.attribute_reads(rule : Syntax::Rule) : Array(Filters::Filter)
      rule.selectors.flat_map do |selector|
        selector.compounds.flat_map do |compound|
          compound.filters.select { |filter| filter.is_a?(Filters::FieldFilter) || filter.is_a?(Filters::MarkFilter) }
        end
      end
    end

    # "reads '.entity', which main.bake:3:3 marks later at the same order", a
    # mark read as `.x`, as its filter writes it.
    private def unseen_warning(filter : Filters::Filter, step : Step, editor : Step) : Diagnostics::Diagnostic
      read = filter.is_a?(Filters::MarkFilter) ? ".#{filter.name}" : filter.name
      verb = editor.action.mark? ? "marks" : "edits"
      advice = if editor.key == step.key
                 "later at the same order"
               else
                 "after this build, in the configure phase; build it in a later tier"
               end

      text = "reads '#{read}', which #{editor.rule.position} #{verb} #{advice}"

      Diagnostics::Diagnostic.at(filter.position, Diagnostics::Diagnostic::WARNING, text, code: CODE)
    end

    # A build, a mark or `exclude()` on a list of them, is seen unless one
    # later at the same order.
    private def unseen?(reader : Step, editor : Step) : Bool
      return editor.sequence > reader.sequence if editor.key == reader.key

      !editor.build && !reader.tier.nil? && reader.tier == editor.tier
    end
  end
end
