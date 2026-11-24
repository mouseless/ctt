module Ctt::Transforming
  class OrderWarnings
    CODE    = "reads-later"
    VERBS   = {Action::Mark => "marks", Action::Child => "builds", Action::Custom => "sets"}
    UNMARKS = "unmarks"

    record Read, position : Position, text : String, id : Int32, types : Array(Int32)? = nil,
      through : Syntax::Value? = nil, inherited : Bool = false
    record Unseen, sequence : Int32, at : Position, warning : Diagnostics::Diagnostic

    @editing : Hash(Int32, Array(Step))

    def initialize(@steps : Array(Step), @selectors : SelectorChecker? = nil)
      @editing = @steps.group_by(&.name_id)
    end

    def warnings : Array(Diagnostics::Diagnostic)
      warned = Set({Position, Int32}).new
      warnings = [] of Unseen
      @steps.each do |step|
        reads = OrderWarnings.attribute_reads(step.rule) +
                OrderWarnings.value_reads(step.declaration.values, OrderWarnings.subject_types(step.rule))
        reads.each do |written|
          read = reached(written, step)
          editors = @editing[read.id]? || next
          editor = editors.find do |edit|
            edit.rule != step.rule && unseen?(step, edit) && overlap?(read.types, OrderWarnings.subject_types(edit.rule))
          end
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
          types = compound_types(compound)
          compound.simple_selectors.flat_map do |simple_selector|
            on = simple_selector.is_a?(Selectors::AttributeNodeSelector) ? nil : types
            reads(simple_selector, simple_selector, "").map { |read| read.copy_with(types: on) }
          end
        end
      end
    end

    def self.value_reads(values : Array(Syntax::Value), types : Array(Int32)? = nil) : Array(Read)
      values.flat_map do |value|
        own = if value.kind.call? && value.text.in?(Functions::Attr::NAME, Functions::Var::NAME)
                read = value.args.first
                inherited = value.text == Functions::Var::NAME
                [Read.new(read.position, read.text, Domain::Names.id(read.text), types, value.from.first?, inherited)]
              else
                [] of Read
              end

        nested = value.kind.call? || value.kind.entry? || value.kind.block?
        own + value_reads(nested ? value.args : [] of Syntax::Value, types)
      end
    end

    private def reached(read : Read, step : Step) : Read
      selectors = @selectors || return read
      schema = selectors.schema || return read
      named = step.rule.selectors.first?.try { |selector| selectors.named_type_of(selector) }
      if through = read.through
        reached = Functions.given(through, Functions::Checking.new(named, selectors)).try(&.node)
        type = reached.try { |keyword| schema.node_type(keyword) }

        return read.copy_with(types: type.try { |reached_type| [Domain::Names.id(reached_type.keyword)] })
      end
      return read unless read.inherited && named

      read.copy_with(types: (ancestors(schema, named) + [named]).map { |type| Domain::Names.id(type.keyword) })
    end

    private def ancestors(schema : Domain::Schema, node_type : Domain::NodeType) : Array(Domain::NodeType)
      found = [] of Domain::NodeType
      pending = schema.parents(node_type)
      until pending.empty?
        parent = pending.pop
        next if found.includes?(parent)

        found << parent
        pending.concat(schema.parents(parent))
      end

      found
    end

    def self.subject_types(rule : Syntax::Rule) : Array(Int32)?
      named = rule.selectors.map { |selector| compound_types(selector.compounds.last) }
      return nil if named.any?(&.nil?)

      named.compact.flatten.uniq
    end

    private def self.compound_types(compound : Syntax::Compound) : Array(Int32)?
      types = compound.simple_selectors.select(Selectors::TypeSelector).reject(&.pseudo?).map(&.id)
      types.empty? ? nil : types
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
               elsif step.action.custom?
                 "after this custom property, in the #{editor.phase.build? ? "build" : "configure"} phase; " \
                 "set it in a later tier"
               else
                 "after this build, in the configure phase; build it in a later tier"
               end

      text = "reads '#{read.text}', which #{editor.rule.position} #{verb} #{advice}"

      Diagnostics::Diagnostic.at(read.position, Diagnostics::Diagnostic::SEVERITY_WARNING, text, code: CODE)
    end

    private def overlap?(read : Array(Int32)?, written : Array(Int32)?) : Bool
      return true if read.nil? || written.nil?

      read.any? { |type| written.includes?(type) }
    end

    private def unseen?(reader : Step, editor : Step) : Bool
      return editor.sequence > reader.sequence if editor.key == reader.key

      return false if reader.tier.nil? || reader.tier != editor.tier
      return !editor.action.custom? if reader.action.custom?

      reader.phase.build? && editor.phase.configure?
    end
  end
end
