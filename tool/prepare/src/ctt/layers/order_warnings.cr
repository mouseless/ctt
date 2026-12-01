module Ctt::Layers
  class OrderWarnings
    CODE  = "reads-later"
    VERBS = {
      Attributes::AttributeType::Mark     => "marks",
      Attributes::AttributeType::NodeType => "builds",
      Attributes::AttributeType::Ref      => "builds",
    }
    EDITS   = "edits"
    SETS    = "sets"
    UNMARKS = "unmarks"

    PSEUDO_NODE = "::"

    record Read,
      position : Position,
      text : String,
      id : Int32,
      types : Array(Int32)? = nil,
      through : Syntax::Value? = nil,
      inherited : Bool = false
    record Unseen, sequence : Int32, at : Position, warning : Diagnostics::Diagnostic

    def self.attribute_reads(rule : Syntax::Rule) : Array(Read)
      found = [] of Read
      rule.selectors.each do |selector|
        selector.compounds.each_with_index do |compound, at|
          if !rule.block && (part = compound.pseudo_node) && at < selector.compounds.size - 1
            found << Read.new(part.position, "#{PSEUDO_NODE}#{part.name}", part.name.naming.id, compound_types(compound))
          end
          types = nil
          typed = false
          compound.simple_selectors.each do |simple_selector|
            next unless reads?(simple_selector)

            types, typed = compound_types(compound), true unless typed
            on = simple_selector.is_a?(Selectors::AttributeNodeSelector) ? nil : types
            reads(simple_selector, simple_selector, "").each { |read| found << read.copy_with(types: on) }
          end
        end
      end

      found
    end

    def self.reads?(rule : Syntax::Rule) : Bool
      rule.selectors.any? do |selector|
        selector.compounds.any? { |compound| compound.simple_selectors.any? { |simple| reads?(simple) } }
      end
    end

    def self.value_reads(
      values : Array(Syntax::Value),
      types : Array(Int32)? = nil,
    ) : Array(Read)
      values.flat_map do |value|
        function = Functions.reading(value)
        read = function.try(&.attribute_read(value))
        own = if function && read
                inherited = function.reads_inherited?
                [Read.new(read.position, read.text, read.text.naming.id, types, value.from.first?, inherited)]
              else
                [] of Read
              end

        nested = value.kind.call? || value.kind.entry? || value.kind.block?
        own + value_reads(nested ? value.args : [] of Syntax::Value, types)
      end
    end

    def self.subject_types(rule : Syntax::Rule) : Array(Int32)?
      named = rule.selectors.map { |selector| compound_types(selector.compounds.last) }
      return nil if named.any?(&.nil?)

      named.compact.flatten.uniq
    end

    private def self.compound_types(compound : Syntax::Compound) : Array(Int32)?
      types = nil
      compound.simple_selectors.each do |simple_selector|
        next unless simple_selector.is_a?(Selectors::TypeSelector) && !simple_selector.pseudo?

        (types ||= [] of Int32) << simple_selector.id
      end

      types
    end

    private def self.reads?(simple_selector : Selectors::ExtensionSelector | Selectors::AttributeSelector) : Bool
      true
    end

    private def self.reads?(simple_selector : Selectors::AttributeNodeSelector) : Bool
      simple_selector.simple_selectors.any? { |inner| reads?(inner) }
    end

    private def self.reads?(simple_selector : Selectors::SimpleSelector) : Bool
      false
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
      own = Read.new(at.position, "#{path}#{simple_selector.name}", simple_selector.id)

      [own] + simple_selector.simple_selectors.flat_map { |inner| reads(inner, at, "#{path}#{simple_selector.name}.") }
    end

    private def self.reads(
      simple_selector : Selectors::SimpleSelector,
      at : Selectors::SimpleSelector,
      path : String,
    ) : Array(Read)
      [] of Read
    end

    @editing : Hash(Int32, Array(Declarations::Step))

    def initialize(
      @steps : Array(Declarations::Step),
      @selectors : Selectors::SelectorChecker? = nil,
      @custom_only : Bool = false,
    )
      @editing = @steps.group_by(&.name_id)
    end

    def warnings : Array(Diagnostics::Diagnostic)
      warned = Set({Position, Int32}).new
      warnings = [] of Unseen
      @steps.each do |step|
        reads = reads(step)
        reads.each do |written|
          read = reached(written, step)
          editors = @editing[read.id]? || next
          editor = editors.find do |edit|
            edit.rule != step.rule && unseen?(step, edit) &&
              overlap?(read.types, OrderWarnings.subject_types(edit.rule))
          end
          next unless editor && warned.add?({read.position, read.id})

          warnings << Unseen.new(step.sequence, read.position, unseen_warning(read, step, editor))
        end
      end

      in_written_order(warnings)
    end

    private def reads(step : Declarations::Step) : Array(Read)
      values = OrderWarnings.value_reads(step.declaration.values, OrderWarnings.subject_types(step.rule))
      return values.select(&.text.naming.custom?) if @custom_only

      OrderWarnings.attribute_reads(step.rule) + values
    end

    private def in_written_order(warnings : Array(Unseen)) : Array(Diagnostics::Diagnostic)
      warnings.sort_by { |unseen| {unseen.sequence, unseen.at.line, unseen.at.column} }.map(&.warning)
    end

    private def reached(read : Read, step : Declarations::Step) : Read
      selectors = @selectors || return read
      schema = selectors.schema
      named = step.rule.selectors.first?.try { |selector| selectors.named_type_of(selector) }
      if through = read.through
        reached = Functions.given(through, Functions::Checking.new(named, selectors)).try(&.node)
        type = reached.try { |keyword| schema.node_type(keyword) }

        return read.copy_with(types: type.try { |reached_type| [reached_type.keyword.naming.id] })
      end
      return read unless read.inherited && named

      read.copy_with(types: (ancestors(schema, named) + [named]).map { |type| type.keyword.naming.id })
    end

    private def ancestors(schema : Schemas::Schema, node_type : Schemas::NodeType) : Array(Schemas::NodeType)
      found = [] of Schemas::NodeType
      pending = schema.parents(node_type)
      until pending.empty?
        parent = pending.pop
        next if found.includes?(parent)

        found << parent
        pending.concat(schema.parents(parent))
      end

      found
    end

    private def unseen_warning(
      read : Read,
      step : Declarations::Step,
      editor : Declarations::Step,
    ) : Diagnostics::Diagnostic
      verb = verb(editor)
      advice = if editor.key == step.key
                 "later at the same order; give one of them an order to say which runs first"
               elsif step.custom_attribute?
                 "after this custom attribute, in the #{editor.phase.try(&.build?) ? "build" : "configure"} phase; " \
                 "set it in a later tier"
               else
                 "after this build, in the configure phase; build it in a later tier"
               end

      text = "reads '#{read.text}', which #{editor.rule.position} #{verb} #{advice}"

      Diagnostics::Diagnostic.at(read.position, Diagnostics::Diagnostic::SEVERITY_WARNING, text, code: CODE)
    end

    private def verb(editor : Declarations::Step) : String
      type = editor.attribute_type || return SETS
      return EDITS if editor.function
      return UNMARKS if type.mark? && editor.value.try { |value| value.raw.nil? || value.raw == false }

      VERBS[type]? || EDITS
    end

    private def overlap?(read : Array(Int32)?, written : Array(Int32)?) : Bool
      return true if read.nil? || written.nil?

      read.any? { |type| written.includes?(type) }
    end

    private def unseen?(reader : Declarations::Step, editor : Declarations::Step) : Bool
      return editor.sequence > reader.sequence if editor.key == reader.key

      return false if reader.tier.nil? || reader.tier != editor.tier
      return !editor.custom_attribute? if reader.custom_attribute?

      (reader.phase.try(&.build?) && editor.phase.try(&.configure?)) || false
    end
  end
end
