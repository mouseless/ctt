module Bake::Baking
  # A rule reading an attribute that's edited after it never sees the
  # value: a build when a configure in its tier sets it, since phases are
  # never written, or any rule when one in the same order, written
  # after it, does. Warned at the filter, naming the first such editor.
  class OrderWarnings
    CODE = "reads-later"
    # How a warning says what a rule giving the value does, by its action;
    # any other edits.
    VERBS = {Action::Mark => "marks", Action::Child => "builds"}

    # An attribute a selector reads: the filter reading it, where a warning
    # points, the name as the selector writes it, `.entity` or `held.path`,
    # and the attribute's name id.
    record Read, filter : Selectors::SimpleSelector, text : String, id : Int32

    def initialize(@steps : Array(Step))
    end

    def warnings : Array(Diagnostics::Diagnostic)
      warned = Set({Position, Int32}).new
      warnings = [] of Diagnostics::Diagnostic
      @steps.each do |step|
        OrderWarnings.attribute_reads(step.rule).each do |read|
          editor = @steps.find do |edit|
            edit.rule != step.rule && edit.name_id == read.id && unseen?(step, edit)
          end
          next unless editor && warned.add?({step.rule.position, read.id})

          warnings << unseen_warning(read, step, editor)
        end
      end

      warnings
    end

    # The attributes a rule's selectors read: `[rank]`, `[id^="Get"]`,
    # `.entity`, and across a child node or a ref, the attribute read on it,
    # `[held.path="x"]`.
    def self.attribute_reads(rule : Syntax::Rule) : Array(Read)
      rule.selectors.flat_map do |selector|
        selector.compounds.flat_map { |compound| compound.filters.flat_map { |filter| reads(filter, filter, "") } }
      end
    end

    private def self.reads(filter : Selectors::ExtensionSelector, at : Selectors::SimpleSelector, path : String) : Array(Read)
      [Read.new(at, path.empty? ? ".#{filter.name}" : "#{path}.#{filter.name}", filter.id)]
    end

    private def self.reads(filter : Selectors::AttributeSelector, at : Selectors::SimpleSelector, path : String) : Array(Read)
      [Read.new(at, "#{path}#{filter.name}", filter.id)]
    end

    private def self.reads(filter : Selectors::AttributeNodeSelector, at : Selectors::SimpleSelector, path : String) : Array(Read)
      filter.filters.flat_map { |inner| reads(inner, at, "#{path}#{filter.name}.") }
    end

    # A kind or an ID reads no attribute a rule edits.
    private def self.reads(filter : Selectors::SimpleSelector, at : Selectors::SimpleSelector, path : String) : Array(Read)
      [] of Read
    end

    # "reads '.entity', which main.bake:3:3 marks later at the same order",
    # as the selector writes what it reads.
    private def unseen_warning(read : Read, step : Step, editor : Step) : Diagnostics::Diagnostic
      verb = VERBS[editor.action]? || "edits"
      advice = if editor.key == step.key
                 "later at the same order"
               else
                 "after this build, in the configure phase; build it in a later tier"
               end

      text = "reads '#{read.text}', which #{editor.rule.position} #{verb} #{advice}"

      Diagnostics::Diagnostic.at(read.filter.position, Diagnostics::Diagnostic::WARNING, text, code: CODE)
    end

    # A build, a mark or `exclude()` on a list of them, is seen unless one
    # later at the same order.
    private def unseen?(reader : Step, editor : Step) : Bool
      return editor.sequence > reader.sequence if editor.key == reader.key

      !editor.build && !reader.tier.nil? && reader.tier == editor.tier
    end
  end
end
