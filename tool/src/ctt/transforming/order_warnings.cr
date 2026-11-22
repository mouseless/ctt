module Ctt::Transforming
  # A rule reading an attribute that's edited after it never sees the
  # value: a build when a configure in its tier sets it, since phases are
  # never written, or any rule when one in the same order, written
  # after it, does. Warned at the selector, or an `attr()`'s attribute,
  # naming the first such editor.
  class OrderWarnings
    CODE = "reads-later"
    # How a warning says what a rule giving the value does, by its action;
    # any other edits, and a mark's `none` or `false` unmarks.
    VERBS   = {Action::Mark => "marks", Action::Child => "builds"}
    UNMARKS = "unmarks"

    # An attribute a selector or an `attr()` reads: where a warning points,
    # the name as the sheet writes it, `.entity` or `held.path`, and the
    # attribute's name id.
    record Read, position : Position, text : String, id : Int32
    record Unseen, sequence : Int32, at : Position, warning : Diagnostics::Diagnostic

    # The steps by the attribute each edits, in order: a read searches only
    # those of its attribute, not every step, as 10,000 rules need.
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

    # The attributes a rule's selectors read: `[rank]`, `[id^="Get"]`,
    # `.entity`, and across a child node or a ref, the attribute read on it,
    # `[held.path="x"]`.
    def self.attribute_reads(rule : Syntax::Rule) : Array(Read)
      rule.selectors.flat_map do |selector|
        selector.compounds.flat_map do |compound|
          compound.simple_selectors.flat_map { |simple_selector| reads(simple_selector, simple_selector, "") }
        end
      end
    end

    # The attributes a declaration's `attr()` calls read, in its fallback,
    # in `keys()` and in a hash's entries too.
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

    # A node type or an ID reads no attribute a rule edits.
    private def self.reads(
      simple_selector : Selectors::SimpleSelector,
      at : Selectors::SimpleSelector,
      path : String,
    ) : Array(Read)
      [] of Read
    end

    # "reads '.entity', which main.ctts:3:3 marks later at the same order;
    # give one of them an order ...", as the selector writes what it reads.
    private def unseen_warning(read : Read, step : Step, editor : Step) : Diagnostics::Diagnostic
      verb = VERBS[editor.action]? || "edits"
      verb = UNMARKS if editor.action.mark? && editor.value.try { |value| value.raw.nil? || value.raw == false }
      advice = if editor.key == step.key
                 "later at the same order; give one of them an order to say which runs first"
               else
                 "after this build, in the configure phase; build it in a later tier"
               end

      text = "reads '#{read.text}', which #{editor.rule.position} #{verb} #{advice}"

      Diagnostics::Diagnostic.at(read.position, Diagnostics::Diagnostic::WARNING, text, code: CODE)
    end

    # At the same order, the writer written later is unseen. Across orders,
    # their order says which runs first, but a build never sees a configure
    # in its tier, as phases outrank levels and offsets.
    private def unseen?(reader : Step, editor : Step) : Bool
      return editor.sequence > reader.sequence if editor.key == reader.key

      reader.build && !editor.build && !reader.tier.nil? && reader.tier == editor.tier
    end
  end
end
