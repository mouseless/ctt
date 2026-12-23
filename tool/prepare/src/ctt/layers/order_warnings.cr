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

    record Edit, declaration : Declarations::Declaration, types : Array(Int32)?, verb : String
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
      rule.selectors.each { |selector| selector_reads(selector, !rule.block, found) }

      found
    end

    private def self.selector_reads(
      selector : Syntax::Selector,
      steps : Bool,
      found : Array(Read),
      ending_types : Array(Int32)? = nil,
    ) : Nil
      selector.compounds.each_with_index do |compound, at|
        last = at == selector.compounds.size - 1
        if steps && (part = compound.pseudo_node) && !last
          found << Read.new(part.position, "#{PSEUDO_NODE}#{part.name}", part.name.naming.id, compound_types(compound))
        end
        types = compound_types(compound) || (ending_types if last)
        compound.simple_selectors.each do |simple_selector|
          if simple_selector.is_a?(Selectors::LogicalSelector) && simple_selector.paths?
            simple_selector.selectors.each { |path| selector_reads(path, steps, found, types) }
            next
          end
          next unless reads?(simple_selector)

          on = simple_selector.is_a?(Selectors::AttributeNodeSelector) ? nil : types
          reads(simple_selector, simple_selector, "").each { |read| found << read.copy_with(types: on) }
        end
      end
    end

    def self.reads?(rule : Syntax::Rule) : Bool
      rule.selectors.any? { |selector| reads?(selector) }
    end

    private def self.reads?(selector : Syntax::Selector) : Bool
      selector.compounds.any? { |compound| compound.simple_selectors.any? { |simple| reads?(simple) } }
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

        nested = value.kind.call? || value.kind.json? || value.kind.entry? || value.kind.block?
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
        next unless simple_selector.node_type_name

        (types ||= [] of Int32) << simple_selector.id
      end

      types
    end

    private def self.reads?(
      simple_selector : Selectors::ExtensionSelector | Selectors::AttributeSelector | Selectors::RelSelector |
                        Selectors::AttributeNodeSelector,
    ) : Bool
      true
    end

    private def self.reads?(simple_selector : Selectors::LogicalSelector) : Bool
      simple_selector.paths? && simple_selector.selectors.any? { |path| reads?(path) }
    end

    private def self.reads?(simple_selector : Selectors::SimpleSelector) : Bool
      false
    end

    private def self.reads(
      simple_selector : Selectors::ExtensionSelector,
      at : Selectors::SimpleSelector,
      path : String,
    ) : Array(Read)
      [Read.new(at.position, "#{path}.#{simple_selector.name}", simple_selector.id)]
    end

    private def self.reads(
      simple_selector : Selectors::RelSelector,
      at : Selectors::SimpleSelector,
      path : String,
    ) : Array(Read)
      [Read.new(at.position, "#{path}#{simple_selector}", simple_selector.id)]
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
      simple_selector : Selectors::LogicalSelector,
      at : Selectors::SimpleSelector,
      path : String,
    ) : Array(Read)
      return [] of Read unless simple_selector.paths?

      inner = simple_selector.selectors.flat_map(&.compounds).flat_map(&.simple_selectors)
      inner.flat_map { |selector| reads(selector, at, path) }
    end

    private def self.reads(
      simple_selector : Selectors::SimpleSelector,
      at : Selectors::SimpleSelector,
      path : String,
    ) : Array(Read)
      [] of Read
    end

    @editing : Hash(Int32, Array(Edit))

    def initialize(
      @declarations : Array(Declarations::Declaration),
      @selectors : Selectors::SelectorChecker? = nil,
      @custom_only : Bool = false,
    )
      @editing = editing
    end

    def warnings : Array(Diagnostics::Diagnostic)
      warned = Set({Position, Int32}).new
      warnings = [] of Unseen
      @declarations.each do |declaration|
        next if declaration.rule.allows?(CODE)

        reads(declaration).each do |written|
          read = reached(written, declaration)
          editor = @editing[read.id]?.try &.find do |edit|
            edit.declaration.rule != declaration.rule && unseen?(declaration, edit.declaration) &&
              overlap?(read.types, edit.types)
          end
          next unless editor && warned.add?({read.position, read.id})

          warnings << Unseen.new(declaration.sequence, read.position, unseen_warning(read, declaration, editor))
        end
      end

      in_written_order(warnings)
    end

    private def editing : Hash(Int32, Array(Edit))
      edits = {} of Int32 => Array(Edit)
      @declarations.each do |declaration|
        edit = Edit.new(declaration, written_types(declaration.rule), verb(declaration))
        declaration.edited_names.each { |id| (edits[id] ||= [] of Edit) << edit }
        @selectors.try do |selectors|
          far_ends(declaration, selectors).each { |id, far| (edits[id] ||= [] of Edit) << far }
        end
      end

      edits
    end

    private def far_ends(
      declaration : Declarations::Declaration,
      selectors : Selectors::SelectorChecker,
    ) : Array({Int32, Edit})
      none = [] of {Int32, Edit}
      return none unless declaration.attribute_type.try(&.ref?)

      owner = declaration.rule.selectors.first?.try { |selector| selectors.named_type_of(selector) } || return none
      attribute = owner.attribute_named(declaration.name) || return none
      relation = attribute.relation || return none
      fars = selectors.schema.pointed(attribute)
      return none if fars.empty?

      built = fars.flat_map { |far| [{relation.role, far}, {relation.opposite, far}] }
      built << {relation.opposite_role, owner}

      built.compact_map do |name, on|
        name.try { |found| {found.naming.id, Edit.new(declaration, [on.keyword.naming.id], verb(on, found))} }
      end
    end

    private def verb(node_type : Schemas::NodeType, name : String) : String
      node_type.attribute_named(name).try { |attribute| VERBS[attribute.attribute_type]? } || EDITS
    end

    private def written_types(rule : Syntax::Rule) : Array(Int32)?
      named = OrderWarnings.subject_types(rule)
      return named if named || !rule.block

      selectors = @selectors || return nil
      held = rule.selectors.map { |selector| selectors.named_type_of(selector) }
      return nil if held.any?(&.nil?)

      held.compact.map(&.keyword.naming.id).uniq
    end

    private def reads(declaration : Declarations::Declaration) : Array(Read)
      values = OrderWarnings.value_reads(declaration.read_values, OrderWarnings.subject_types(declaration.rule))
      return values.select(&.text.naming.custom?) if @custom_only

      OrderWarnings.attribute_reads(declaration.rule) + values
    end

    private def in_written_order(warnings : Array(Unseen)) : Array(Diagnostics::Diagnostic)
      warnings.sort_by { |unseen| {unseen.sequence, unseen.at.line, unseen.at.column} }.map(&.warning)
    end

    private def reached(read : Read, declaration : Declarations::Declaration) : Read
      selectors = @selectors || return read
      schema = selectors.schema
      named = declaration.rule.selectors.first?.try { |selector| selectors.named_type_of(selector) }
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
      pending = schema.parents(node_type).dup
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
      declaration : Declarations::Declaration,
      edit : Edit,
    ) : Diagnostics::Diagnostic
      editor = edit.declaration
      advice = if editor.key == declaration.key
                 "later at the same order; give one of them an order to say which runs first"
               elsif declaration.custom_attribute?
                 "after this custom attribute, in the #{editor.phase.try(&.build?) ? "build" : "configure"} phase; " \
                 "set it in a later tier"
               else
                 "after this build, in the configure phase; build it in a later tier"
               end

      text = "reads '#{read.text}', which #{editor.rule.position} #{edit.verb} #{advice}"

      Diagnostics::Diagnostic.at(read.position, Diagnostics::Diagnostic::SEVERITY_WARNING, text, code: CODE)
    end

    private def verb(editor : Declarations::Declaration) : String
      type = editor.attribute_type || return SETS
      return EDITS if editor.function
      return UNMARKS if type.mark? && editor.value.try { |value| value.none? || value == false }

      VERBS[type]? || EDITS
    end

    private def overlap?(read : Array(Int32)?, written : Array(Int32)?) : Bool
      return true if read.nil? || written.nil?

      read.any? { |type| written.includes?(type) }
    end

    private def unseen?(reader : Declarations::Declaration, editor : Declarations::Declaration) : Bool
      return editor.sequence > reader.sequence if editor.key == reader.key

      return false if reader.tier.nil? || reader.tier != editor.tier
      return !editor.custom_attribute? if reader.custom_attribute?

      (reader.phase.try(&.build?) && editor.phase.try(&.configure?)) || false
    end
  end
end
