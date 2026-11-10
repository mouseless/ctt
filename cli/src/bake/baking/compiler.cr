require "../diagnostics/collecting"

module Bake::Baking
  # Prepare's last step: checks every rule against the definitions and the
  # schema, and places every declaration by its order, into a Program.
  class Compiler
    include Diagnostics::Collecting

    ADD    = "add"
    REMOVE = "remove"
    # A mark's value that marks it, as `true` does.
    AUTO  = "auto"
    VERBS = {ADD => "added", REMOVE => "removed"}

    TARGET   = "target"
    MULTIPLE = "multiple"
    # How messages name a node of no particular kind.
    ANY_KIND     = "member"
    TYPES        = ["string", "number", "boolean", "array", "object"]
    JSON_NULL    = "null"
    JSON_INTEGER = "integer"

    LITERALS = {
      Syntax::ValueKind::Text    => "string",
      Syntax::ValueKind::Number  => "number",
      Syntax::ValueKind::Boolean => "boolean",
    }

    @types : Hash(String, Domain::AnnotationType)
    @kinds : Set(String)
    @reads = {} of Position => Hash(Int32, Filters::AnnotationFilter)

    def initialize(
      @bundle : Loading::Bundle,
      @schema : Domain::Schema?,
      @layers : Layers,
      @defaults : Hash(String, Syntax::OrderSpec),
    )
      @kinds = (@schema.try(&.keywords) || [] of String).to_set
      @types = @bundle.definitions.to_h { |definition| {definition.name, annotation_type(definition)} }
    end

    # Steps apply by order, then in the order they were written.
    def compile : Program
      steps = [] of Step
      rules = [] of TracedRule
      @bundle.targets.each { |target| checking { collect(target, steps, rules) } }
      steps.sort_by! { |step| {step.key, step.sequence} }

      required = @types.each_value.to_h do |type|
        {type.key, type.properties.compact_map { |name, property| name unless property.nullable }}
      end

      Program.new(
        steps,
        rules,
        @bundle.warnings + @layers.warnings + order_warnings(steps) + phase_warnings(steps),
        required,
      )
    end

    # A rule reading an annotation that a rule in the same order slot adds
    # later never sees it: only where the two are written decides, so warn
    # at the filter. Different orders, or the adder first, are as meant.
    private def order_warnings(steps : Array(Step)) : Array(Diagnostics::Diagnostic)
      adds = steps.select(&.action.add?).group_by(&.key)
      warned = Set({Position, Int32}).new
      steps.compact_map do |step|
        later = adds[step.key]?.try do |same_order|
          same_order.find do |add|
            add.sequence > step.sequence && add.rule != step.rule && reads(step.rule)[add.name_id]?
          end
        end
        next unless later && warned.add?({step.rule.position, later.name_id})

        filter = reads(step.rule)[later.name_id]
        Diagnostics::Diagnostic.at(
          filter.position,
          Diagnostics::Diagnostic::WARNING,
          "reads '.#{filter.name}', which #{later.rule.position} adds later at the same order; " \
          "give one of them an order",
        )
      end
    end

    # A rule reading a property or an attribute that's edited after it never
    # sees the value: a build when a configure in its tier sets it, since
    # phases are never written, or any rule when one in the same order slot,
    # written after it, does. Warned at the filter, naming the first such
    # editor.
    private def phase_warnings(steps : Array(Step)) : Array(Diagnostics::Diagnostic)
      edits = steps.select { |step| step.action.edit? && step.property }
      warned = Set({Position, Int32, String}).new
      attribute_edits = steps.select { |step| step.action.field? || step.action.mark? }
      warnings = [] of Diagnostics::Diagnostic
      steps.each do |step|
        property_reads(step.rule).each do |filter, property|
          editor = edits.find do |edit|
            edit.rule != step.rule && edit.name_id == filter.id && edit.property == property && unseen?(step, edit)
          end
          next unless editor && warned.add?({step.rule.position, filter.id, property})

          warnings << unseen_warning(filter.position, "#{filter.name}.#{property}", step, editor)
        end
        attribute_reads(step.rule).each do |filter|
          editor = attribute_edits.find do |edit|
            edit.rule != step.rule && edit.name_id == filter.id && unseen?(step, edit)
          end
          next unless editor && warned.add?({step.rule.position, filter.id, ""})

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

      !editor.action.mark? && !reader.action.edit? && !reader.tier.nil? && reader.tier == editor.tier
    end

    # The properties a rule's `:annotation(name [field])` filters read.
    private def property_reads(rule : Syntax::Rule) : Array({Filters::AnnotationFilter, String})
      reads(rule).values.flat_map { |filter| filter.filters.map { |field| {filter, field.name} } }
    end

    # The annotations a rule's selectors read, by id: `.entity` and
    # `:annotation(entity …)`, in any compound and inside references.
    private def reads(rule : Syntax::Rule) : Hash(Int32, Filters::AnnotationFilter)
      @reads[rule.position] ||= begin
        found = {} of Int32 => Filters::AnnotationFilter
        rule.selectors.each { |selector| selector.compounds.each { |compound| collect_reads(compound.filters, found) } }
        found
      end
    end

    private def collect_reads(filters : Array(Filters::Filter), found : Hash(Int32, Filters::AnnotationFilter)) : Nil
      filters.each do |filter|
        found[filter.id] ||= filter if filter.is_a?(Filters::AnnotationFilter)
        collect_reads(filter.filters.map(&.as(Filters::Filter)), found) if filter.is_a?(Filters::ReferenceFilter)
      end
    end

    private def annotation_type(definition : Syntax::AnnotationDefinition) : Domain::AnnotationType
      targets = [] of String
      multiple = false
      properties = {} of String => Domain::Property
      definition.settings.each do |setting|
        case setting.name
        when TARGET   then targets = target_kinds(setting)
        when MULTIPLE then multiple = setting.values.first?.try(&.text) != "false"
        else               checking { properties[setting.name] = property(setting) }
        end
      end

      Domain::AnnotationType.new(definition.name, targets, multiple, properties)
    end

    # The kinds an annotation may sit on, known to the schema when there
    # is one.
    private def target_kinds(setting : Syntax::Setting) : Array(String)
      kinds = [] of String
      setting.values.each do |value|
        checking do
          unless @schema.nil? || @kinds.includes?(value.text)
            raise UnknownKindError.new(value.position, value.text, @kinds)
          end

          kinds << value.text
        end
      end

      kinds
    end

    private def property(setting : Syntax::Setting) : Domain::Property
      value = setting.values.first? || raise MissingTypeError.new(setting.position, setting.name)
      type = value.text
      raise Diagnostics::NotSupportedError.new(setting.position, "#{setting.name}: #{type}") if default?(value)
      raise UnknownTypeError.new(value.position, type) unless TYPES.includes?(type)

      Domain::Property.new(type, value.optional)
    end

    # `visible: true;`, `order: 0;`: a literal declares the property's type
    # and its default.
    private def default?(value : Syntax::SettingValue) : Bool
      value.literal || {"true", "false"}.includes?(value.text)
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
      order = @layers.resolve(@layers.resolve(base, rule.outer), rule.order)
      edited = edited(rule)
      rules << TracedRule.new(
        rule,
        @layers.name(order, phase(rule, rule.declarations.first?)),
        @layers.name(order, Layers::CONFIGURE),
        !reads(rule).empty? || !edited.nil? || !attribute_reads(rule).empty?,
      )
      rule.declarations.each do |declaration|
        checking do
          edited ? configure(rule, edited, declaration, order, steps) : place(rule, declaration, order, steps)
        end
      end
    end

    # `type#order::ui-route { path: "orders"; }`: every declaration sets a
    # property of the annotation the rule ends at.
    # `remove;` there drops the instances its parentheses pick.
    private def configure(
      rule : Syntax::Rule,
      type : Domain::AnnotationType,
      declaration : Syntax::Declaration,
      order : ResolvedOrder,
      steps : Array(Step),
    ) : Nil
      declared = @layers.resolve(order, declaration.order)
      part = rule.pseudo_element
      if VERBS.has_key?(declaration.property)
        unless declaration.property == REMOVE && declaration.value.kind.empty?
          raise VerbOnAnnotationError.new(
            declaration.position,
            declaration.property,
            type.name,
            declaration.value.text,
            kind_of(rule.selectors.first.compounds.last),
          )
        end

        steps << step(rule, declaration, Action::Remove, type, nil, nil, nil, declared, Layers::BUILD, steps.size, part)
      else
        value = value_for(type, declaration)
        steps << step(
          rule,
          declaration,
          Action::Edit,
          type,
          declaration.property,
          value,
          nil,
          declared,
          Layers::CONFIGURE,
          steps.size,
          part,
        )
      end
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
      step(
        rule,
        declaration,
        action,
        declaration.property,
        false,
        [] of String,
        nil,
        value,
        nil,
        order,
        phase,
        sequence,
      ).copy_with(auto: auto, via: via)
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

    # The annotation a rule's `::name` edits.
    private def edited(rule : Syntax::Rule) : Domain::AnnotationType?
      part = rule.pseudo_element || return nil

      @types[part.name]? || raise UnknownAnnotationError.new(part.position, part.name, @types.keys)
    end

    # `add` or `remove` builds; the block after `add` configures what it added.
    # Any other declaration sets a field of the node.
    private def place(
      rule : Syntax::Rule,
      declaration : Syntax::Declaration,
      order : ResolvedOrder,
      steps : Array(Step),
    ) : Nil
      return field(rule, declaration, order, steps) unless VERBS.has_key?(declaration.property)

      type = annotation_for(declaration)
      declared = @layers.resolve(order, declaration.order)
      action = declaration.property == ADD ? Action::Add : Action::Remove
      check_targets(rule, type) if action.add?
      parent = steps.size
      steps << step(rule, declaration, action, type, nil, nil, nil, declared, Layers::BUILD, steps.size)
      raise RemoveBlockError.new(declaration.position) if action.remove? && !declaration.block.empty?

      declaration.block.each do |nested|
        value = value_for(type, nested)
        configured = @layers.resolve(declared, nested.order)
        steps << step(
          rule,
          nested,
          Action::Edit,
          type,
          nested.property,
          value,
          parent,
          configured,
          Layers::CONFIGURE,
          steps.size,
        )
      end
    end

    # A target is a kind filter `add` brings along; a rule asking for another
    # kind can never place the annotation.
    private def check_targets(rule : Syntax::Rule, type : Domain::AnnotationType) : Nil
      return if type.targets.empty?

      rule.selectors.each do |selector|
        kinds = selector.compounds.last.filters.select(&.is_a?(Filters::KindFilter))
        wrong = kinds.find { |filter| !type.targets.includes?(filter.name) } || next
        raise WrongTargetError.new(wrong.position, type.name, type.targets, wrong.name)
      end
    end

    # A step on an annotation of that type.
    private def step(
      rule : Syntax::Rule,
      declaration : Syntax::Declaration,
      action : Action,
      type : Domain::AnnotationType,
      property : String?,
      value : JSON::Any?,
      parent : Int32?,
      order : ResolvedOrder,
      phase : String,
      sequence : Int32,
      part : Syntax::PseudoElement? = nil,
    ) : Step
      step(
        rule,
        declaration,
        action,
        type.key,
        type.multiple,
        type.targets,
        property,
        value,
        parent,
        order,
        phase,
        sequence,
        part,
      )
    end

    # A step, placed by its order in its phase.
    private def step(
      rule : Syntax::Rule,
      declaration : Syntax::Declaration,
      action : Action,
      name : String,
      multiple : Bool,
      targets : Array(String),
      property : String?,
      value : JSON::Any?,
      parent : Int32?,
      order : ResolvedOrder,
      phase : String,
      sequence : Int32,
      part : Syntax::PseudoElement? = nil,
    ) : Step
      Step.new(
        rule,
        declaration,
        action,
        name,
        Domain::Names.id(name),
        multiple,
        targets.map { |kind| Domain::Names.id(kind) },
        property,
        value,
        parent,
        @layers.value(order, phase),
        @layers.name(order, phase),
        order.global ? nil : order.tier,
        sequence,
        part,
      )
    end

    # The annotation an `add` or `remove` names.
    private def annotation_for(declaration : Syntax::Declaration) : Domain::AnnotationType
      value = declaration.value
      raise Parsing::ExpectedError.new(value.position, "an annotation", value.to_s) if value.literal?

      @types[value.text]? || raise UnknownAnnotationError.new(value.position, value.text, @types.keys)
    end

    # A property's value, checked against its declared type.
    private def value_for(type : Domain::AnnotationType, declaration : Syntax::Declaration) : JSON::Any
      property = type.properties[declaration.property]? ||
                 raise UnknownPropertyError.new(
                   declaration.position,
                   type.name,
                   declaration.property,
                   type.properties.keys,
                 )
      value = declaration.value
      raise BareNameError.new(value.position, value.text) if value.kind.name?

      given = LITERALS[value.kind]?
      if given && given != property.type
        raise WrongValueTypeError.new(value.position, declaration.property, property.type, given)
      end

      value.to_json_any
    end

    # `add`, `remove` and marks build what exists; every other declaration
    # configures it.
    private def phase(rule : Syntax::Rule, declaration : Syntax::Declaration?) : String
      built = declaration.nil? || VERBS.has_key?(declaration.property) || marked(rule, declaration) ||
              child_node(rule, declaration)

      built ? Layers::BUILD : Layers::CONFIGURE
    end

    # A pseudo-element ends a selector, the same in every selector of a list.
    private def check(rule : Syntax::Rule) : Nil
      names = rule.selectors.map(&.compounds.last.pseudo_element.try(&.name)).uniq
      raise MixedEditsError.new(rule.position) if names.size > 1

      rule.selectors.each do |selector|
        check_kinds(selector)
        last = selector.compounds.last
        selector.compounds[0...-1].each do |compound|
          compound.pseudo_element.try do |part|
            raise PseudoElementNotLastError.new(part.position, part.name, last.to_s, kind_of(last))
          end
        end
      end
    end

    # The kind a compound names, as messages say it: `type`, or `member`.
    private def kind_of(compound : Syntax::Compound) : String
      compound.filters.find(&.is_a?(Filters::KindFilter)).try(&.name) || ANY_KIND
    end

    # `:annotation(entity[rank])` filters on properties the sheets declare;
    # an annotation only the tree has can hold anything.
    private def check_properties(filter : Filters::AnnotationFilter) : Nil
      type = @types[filter.name]? || return
      filter.filters.each do |field|
        next if type.properties.has_key?(field.name)

        raise UnknownPropertyError.new(field.position, type.name, field.name, type.properties.keys)
      end
    end

    # Kinds come from the schema; `*` is any, and needs no filter.
    private def check_kinds(selector : Syntax::Selector) : Nil
      selector.compounds.each do |compound|
        check_kinds(compound.filters)
        check_attributes(compound)
      end
    end

    # `type.entty`, `type[rnk]`: a filter's attribute is the compound's
    # kind's; one naming no kind skips nodes lacking it.
    private def check_attributes(compound : Syntax::Compound) : Nil
      name = kind_of(compound)
      kind = @schema.try(&.kind(name)) || return
      compound.filters.each do |filter|
        next unless filter.is_a?(Filters::MarkFilter) || filter.is_a?(Filters::FieldFilter)
        next if kind.field(filter.name)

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
        check_properties(filter) if filter.is_a?(Filters::AnnotationFilter)
        next unless filter.is_a?(Filters::KindFilter)
        raise KindPseudoError.new(filter.position, filter.name) if filter.pseudo? && @kinds.includes?(filter.name)
        next if @kinds.includes?(filter.name)

        raise UnknownKindError.new(filter.position, filter.name, @kinds)
      end
    end
  end
end
