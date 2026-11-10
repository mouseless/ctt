require "../diagnostics/collecting"

module Bake::Baking
  # Prepare's last step: checks every rule against the schema, and places
  # every declaration by its order, into a Program.
  class Compiler
    include Diagnostics::Collecting

    # A value that gives an attribute its default, or marks a mark.
    AUTO = "auto"
    # How messages name a node of no particular kind.
    ANY_KIND     = "member"
    JSON_NULL    = "null"
    JSON_INTEGER = "integer"

    LITERALS = {
      Syntax::ValueKind::Text    => "string",
      Syntax::ValueKind::Number  => "number",
      Syntax::ValueKind::Boolean => "boolean",
    }

    @kinds : Set(String)

    def initialize(
      @bundle : Loading::Bundle,
      @schema : Domain::Schema?,
      @layers : Layers,
      @defaults : Hash(String, Syntax::OrderSpec),
    )
      @kinds = (@schema.try(&.keywords) || [] of String).to_set
    end

    # Steps apply by order, then in the order they were written.
    def compile : Program
      steps = [] of Step
      rules = [] of TracedRule
      @bundle.targets.each { |target| checking { collect(target, steps, rules) } }
      steps.sort_by! { |step| {step.key, step.sequence} }

      Program.new(steps, rules, @bundle.warnings + @layers.warnings + phase_warnings(steps))
    end

    # A rule reading an attribute that's edited after it never sees the
    # value: a build when a configure in its tier sets it, since phases are
    # never written, or any rule when one in the same order slot, written
    # after it, does. Warned at the filter, naming the first such editor.
    private def phase_warnings(steps : Array(Step)) : Array(Diagnostics::Diagnostic)
      warned = Set({Position, Int32}).new
      attribute_edits = steps.select { |step| step.action.field? || step.action.mark? }
      warnings = [] of Diagnostics::Diagnostic
      steps.each do |step|
        attribute_reads(step.rule).each do |filter|
          editor = attribute_edits.find do |edit|
            edit.rule != step.rule && edit.name_id == filter.id && unseen?(step, edit)
          end
          next unless editor && warned.add?({step.rule.position, filter.id})

          warnings << unseen_warning(filter.position, filter.name, step, editor)
        end
      end

      warnings
    end

    private def unseen_warning(at : Position, read : String, step : Step, editor : Step) : Diagnostics::Diagnostic
      advice = if editor.key == step.key
                 "later at the same order; give one of them an order"
               else
                 "after this build, in the configure phase; build it in a later tier"
               end

      text = "reads '#{read}', which #{editor.rule.position} edits #{advice}"

      Diagnostics::Diagnostic.at(at, Diagnostics::Diagnostic::WARNING, text)
    end

    # The attributes a rule's selectors read: `[rank]`, `[id^="Get"]`,
    # `.entity`.
    private def attribute_reads(rule : Syntax::Rule) : Array(Filters::Filter)
      rule.selectors.flat_map do |selector|
        selector.compounds.flat_map do |compound|
          compound.filters.select { |filter| filter.is_a?(Filters::FieldFilter) || filter.is_a?(Filters::MarkFilter) }
        end
      end
    end

    # A mark is built, so only one later at the same order goes unseen.
    private def unseen?(reader : Step, editor : Step) : Bool
      return editor.sequence > reader.sequence if editor.key == reader.key

      !editor.action.mark? && !reader.tier.nil? && reader.tier == editor.tier
    end

    # Whether a rule's matches can change during the run: its selectors read
    # attributes, or child nodes.
    private def changing?(rule : Syntax::Rule) : Bool
      return true unless attribute_reads(rule).empty?

      rule.selectors.any? do |selector|
        selector.compounds.any? { |compound| compound.filters.any?(&.is_a?(Filters::ReferenceFilter)) }
      end
    end

    private def collect(target : Syntax::Target, steps : Array(Step), rules : Array(TracedRule)) : Nil
      base = @layers.resolve(@layers.resolve(Layers::BUILT_IN, @defaults[target.kind]?), target.order)
      target.rules.each { |rule| checking { compile_rule(rule, base, steps, rules) } }
    end

    # A rule's checks first; then each declaration on its own, so one wrong
    # declaration doesn't hide another.
    private def compile_rule(
      rule : Syntax::Rule,
      base : ResolvedOrder,
      steps : Array(Step),
      rules : Array(TracedRule),
    ) : Nil
      check(rule)
      order = @layers.resolve(base, rule.order)
      first = @layers.name(order, phase(rule, rule.declarations.first?))
      rules << TracedRule.new(rule, first, @layers.name(order, Layers::CONFIGURE), changing?(rule))
      rule.declarations.each { |declaration| checking { field(rule, declaration, order, steps) } }
    end

    # `type#order { note: "shipped"; }`: a node's own field, in the
    # configure phase; a mark, `entity: auto;`, in the build phase.
    private def field(
      rule : Syntax::Rule,
      declaration : Syntax::Declaration,
      order : ResolvedOrder,
      steps : Array(Step),
    ) : Nil
      value = declaration.value
      child_node(rule, declaration).try { |child| return build_child(rule, declaration, child, order, steps) }
      raise Diagnostics::NotSupportedError.new(value.position, value.text) if value.kind.block?

      mark = marked(rule, declaration)
      auto = auto?(value)
      raise IdEditedError.new(declaration.position) if Domain::Naming.key(declaration.property) == Domain::Node::NAME
      rule.selectors.each do |selector|
        name = kind_of(selector.compounds.last)
        kind = @schema.try(&.kind(name)) || next
        field = kind.field(declaration.property) || raise UnknownAttributeError.new(
          declaration.position,
          name,
          declaration.property,
          kind.fields.map { |known| Domain::Naming.kebab(known) },
        )
        if kind.children.any? { |child| child[0] == field }
          raise ChildrenFieldError.new(declaration.position, declaration.property)
        end

        raise ReferenceFieldError.new(declaration.position, declaration.property) if kind.references.has_key?(field)

        kind.types[field]?.try { |types| check_field_type(declaration, types) } unless auto
      end

      configured = @layers.resolve(order, declaration.order)
      given = value.to_json_any unless auto
      action, phase = mark ? {Action::Mark, Layers::BUILD} : {Action::Field, Layers::CONFIGURE}
      steps << attribute_step(rule, declaration, action, given, configured, phase, steps.size, auto)
    end

    # A step giving one of a node's attributes, by the declaration's name.
    private def attribute_step(
      rule : Syntax::Rule,
      declaration : Syntax::Declaration,
      action : Action,
      value : JSON::Any?,
      order : ResolvedOrder,
      phase : String,
      sequence : Int32,
      auto : Bool,
      via : String? = nil,
    ) : Step
      step(rule, declaration, action, value, order, phase, sequence, auto, via)
    end

    # Whether a value is `auto`; any other bare name is text left unquoted.
    private def auto?(value : Syntax::Value) : Bool
      return false unless value.kind.name?
      raise BareNameError.new(value.position, value.text) unless value.text == AUTO

      true
    end

    # The kind of the child node a declaration gives, if it gives one: by
    # the kinds its selectors name, or any kind for a selector naming none.
    private def child_node(rule : Syntax::Rule, declaration : Syntax::Declaration) : Domain::Kind?
      schema = @schema || return nil
      rule.selectors.each do |selector|
        kinds = schema.kind(kind_of(selector.compounds.last)).try { |kind| [kind] } || schema.kinds.values
        kinds.each do |kind|
          name = kind.field(declaration.property).try { |field| kind.nodes[field]? } || next
          return schema.kinds[name]
        end
      end
    end

    # `ui-route: auto;`, `{ ... }` or `none;`: a child node, built in the
    # build phase; a block's declarations configure the node it builds.
    private def build_child(
      rule : Syntax::Rule,
      declaration : Syntax::Declaration,
      child : Domain::Kind,
      order : ResolvedOrder,
      steps : Array(Step),
    ) : Nil
      value = declaration.value
      auto = auto?(value)
      unless auto || value.kind.null? || value.kind.block?
        raise TypeMismatchError.new(
          value.position,
          declaration.property,
          [child.keyword],
          TypeMismatchError.article(LITERALS[value.kind]),
        )
      end

      built = @layers.resolve(order, declaration.order)
      cleared = JSON::Any.new(nil) if value.kind.null?
      steps << attribute_step(rule, declaration, Action::Child, cleared, built, Layers::BUILD, steps.size, auto)
      declaration.block.each do |nested|
        checking { child_field(rule, nested, child, declaration.property, built, steps) }
      end
    end

    # A declaration in a child node's block: one of the child's attributes,
    # given to the node the block builds.
    private def child_field(
      rule : Syntax::Rule,
      declaration : Syntax::Declaration,
      child : Domain::Kind,
      via : String,
      order : ResolvedOrder,
      steps : Array(Step),
    ) : Nil
      value = declaration.value
      auto = auto?(value)
      raise Diagnostics::NotSupportedError.new(value.position, value.text) if value.kind.block?

      field = child.field(declaration.property) ||
              raise UnknownAttributeError.new(
                declaration.position,
                child.keyword,
                declaration.property,
                child.fields.map { |known| Domain::Naming.kebab(known) },
              )
      child.types[field]?.try { |types| check_field_type(declaration, types) } unless auto

      configured = @layers.resolve(order, declaration.order)
      mark = child.mark?(declaration.property)
      action, phase = mark ? {Action::Mark, Layers::BUILD} : {Action::Field, Layers::CONFIGURE}
      given = value.to_json_any unless auto
      steps << attribute_step(rule, declaration, action, given, configured, phase, steps.size, auto, via: via)
    end

    # The kind a declaration gives a mark on, if it gives one: one its
    # selectors name, or any kind for a selector naming none.
    private def marked(rule : Syntax::Rule, declaration : Syntax::Declaration) : Domain::Kind?
      schema = @schema || return nil
      rule.selectors.each do |selector|
        kinds = schema.kind(kind_of(selector.compounds.last)).try { |kind| [kind] } || schema.kinds.values
        kinds.find(&.mark?(declaration.property)).try { |kind| return kind }
      end
    end

    # A field's value against the schema's `type`: `none` anywhere, since
    # it clears, and a number for an integer only when it's whole.
    private def check_field_type(declaration : Syntax::Declaration, types : Array(String)) : Nil
      value = declaration.value
      return if value.kind.null?

      given = LITERALS[value.kind]? || return
      return if types.includes?(given)

      integer = given == LITERALS[Syntax::ValueKind::Number] && types.includes?(JSON_INTEGER)
      return if integer && value.to_json_any.raw.is_a?(Int)

      shown = integer ? value.text : TypeMismatchError.article(given)

      raise TypeMismatchError.new(value.position, declaration.property, types - [JSON_NULL], shown)
    end

    # A step, placed by its order in its phase.
    private def step(
      rule : Syntax::Rule,
      declaration : Syntax::Declaration,
      action : Action,
      value : JSON::Any?,
      order : ResolvedOrder,
      phase : String,
      sequence : Int32,
      auto : Bool,
      via : String?,
    ) : Step
      name = declaration.property
      Step.new(rule, declaration, action, name, Domain::Names.id(name), value, @layers.value(order, phase),
        @layers.name(order, phase), order.global ? nil : order.tier, sequence, auto, via)
    end

    # Marks and child nodes build what exists; every other declaration
    # configures it.
    private def phase(rule : Syntax::Rule, declaration : Syntax::Declaration?) : String
      built = declaration.nil? || marked(rule, declaration) || child_node(rule, declaration)

      built ? Layers::BUILD : Layers::CONFIGURE
    end

    # A pseudo-element, an attribute as a part, only gives `content`, which
    # isn't built yet; kinds come from the schema.
    private def check(rule : Syntax::Rule) : Nil
      rule.selectors.each do |selector|
        selector.compounds.each do |compound|
          part = compound.pseudo_element || next
          raise Diagnostics::NotSupportedError.new(part.position, "::#{part.name}")
        end
        check_kinds(selector)
      end
    end

    # The kind a compound names, as messages say it: `type`, or `member`.
    private def kind_of(compound : Syntax::Compound) : String
      compound.filters.find(&.is_a?(Filters::KindFilter)).try(&.name) || ANY_KIND
    end

    # Kinds come from the schema; `*` is any, and needs no filter.
    private def check_kinds(selector : Syntax::Selector) : Nil
      selector.compounds.each do |compound|
        check_kinds(compound.filters)
        check_attributes(compound)
      end
    end

    # `type.entty`, `type[rnk]`: a filter's attribute is the compound's
    # kind's, or the ID, which every node has; one naming no kind skips
    # nodes lacking it.
    private def check_attributes(compound : Syntax::Compound) : Nil
      name = kind_of(compound)
      kind = @schema.try(&.kind(name)) || return
      compound.filters.each do |filter|
        next unless filter.is_a?(Filters::MarkFilter) || filter.is_a?(Filters::FieldFilter)
        next if kind.field(filter.name)
        next if filter.is_a?(Filters::FieldFilter) && filter.name == Domain::Node::NAME

        raise UnknownAttributeError.new(
          filter.position,
          name,
          filter.name,
          kind.fields.map { |known| Domain::Naming.kebab(known) },
        )
      end
    end

    private def check_kinds(filters : Array(Filters::Filter)) : Nil
      filters.each do |filter|
        check_kinds(filter.filters) if filter.is_a?(Filters::ReferenceFilter)
        next unless filter.is_a?(Filters::KindFilter)
        raise KindPseudoError.new(filter.position, filter.name) if filter.pseudo? && @kinds.includes?(filter.name)
        next if @kinds.includes?(filter.name)

        raise UnknownKindError.new(filter.position, filter.name, @kinds)
      end
    end
  end
end
