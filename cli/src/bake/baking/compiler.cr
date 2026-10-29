module Bake::Baking
  # Prepare's last step: checks every rule against the definitions and the
  # metamodel, and places every declaration by its order, into a Program.
  class Compiler
    ANNOTATIONS = "annotations"
    ADD         = "add"
    REMOVE      = "remove"
    VERBS       = {ADD => "added", REMOVE => "removed"}

    TARGET   = "target"
    MULTIPLE = "multiple"
    OPPOSITE = "opposite"
    TYPES    = ["string", "number", "boolean", "array", "object"]
    LITERALS = {
      Syntax::ValueKind::Text    => "string",
      Syntax::ValueKind::Number  => "number",
      Syntax::ValueKind::Boolean => "boolean",
    }

    @types : Hash(String, Domain::AnnotationType)
    @kinds : Set(String)

    def initialize(@bundle : Loading::Bundle, @metamodel : Domain::Metamodel?, @layers : Layers, @defaults : Hash(String, Syntax::OrderSpec))
      @kinds = (@metamodel.try(&.keywords) || [] of String).to_set
      @types = @bundle.definitions.to_h { |definition| {definition.name, annotation_type(definition)} }
    end

    # Steps apply by order, then in the order they were written.
    def compile : Program
      steps = [] of Step
      rules = [] of TracedRule
      @bundle.targets.each { |target| collect(target, steps, rules) }
      steps.sort_by! { |step| {step.key, step.sequence} }

      Program.new(steps, rules, @layers.warnings)
    end

    private def annotation_type(definition : Syntax::AnnotationDefinition) : Domain::AnnotationType
      targets = [] of String
      multiple = false
      properties = {} of String => Domain::Property
      definition.settings.each do |setting|
        case setting.name
        when TARGET   then targets = target_kinds(setting)
        when MULTIPLE then multiple = setting.values.first?.try(&.text) != "false"
        when OPPOSITE then nil
        else               properties[setting.name] = property(setting)
        end
      end

      Domain::AnnotationType.new(definition.name, targets, multiple, properties)
    end

    # The kinds an annotation may sit on, known to the metamodel when there
    # is one.
    private def target_kinds(setting : Syntax::Setting) : Array(String)
      setting.values.map do |value|
        kind = value.text
        unless @metamodel.nil? || @kinds.includes?(kind)
          fail(value.position, "unknown kind '#{kind}'#{Diagnostics::Hint.for(kind, @kinds)}")
        end

        kind
      end
    end

    private def property(setting : Syntax::Setting) : Domain::Property
      value = setting.values.first? || fail(setting.position, "'#{setting.name}' needs a type, as in '#{setting.name}: string'")
      type = value.text
      fail(value.position, "unknown type '#{type}'#{Diagnostics::Hint.for(type, TYPES)}") unless TYPES.includes?(type)

      Domain::Property.new(type, value.optional)
    end

    private def collect(target : Syntax::Target, steps : Array(Step), rules : Array(TracedRule)) : Nil
      fail(target.position, "'#{target.kind}' is not supported yet") unless target.kind == ANNOTATIONS

      base = @layers.resolve(@layers.resolve(Layers::BUILT_IN, @defaults[target.kind]?), target.order)
      target.rules.each do |rule|
        check(rule)
        order = @layers.resolve(base, rule.order)
        rules << TracedRule.new(rule, @layers.name(order, phase(rule.declarations.first?)), @layers.name(order, Layers::CONFIGURE))
        if edited = element(rule)
          rule.declarations.each { |declaration| configure(rule, edited, declaration, order, steps) }
        else
          rule.declarations.each { |declaration| place(rule, declaration, order, steps) }
        end
      end
    end

    # `add` or `remove` builds; the block after `add` configures what it added.
    private def place(rule : Syntax::Rule, declaration : Syntax::Declaration, order : ResolvedOrder, steps : Array(Step)) : Nil
      type = annotation_for(declaration)
      declared = @layers.resolve(order, declaration.order)
      action = declaration.property == ADD ? Action::Add : Action::Remove
      check_targets(rule, type) if action.add?
      parent = steps.size
      steps << step(rule, declaration, action, type, nil, nil, nil, declared, Layers::BUILD, steps.size)
      fail(declaration.position, "'#{REMOVE}' takes no block") if action.remove? && !declaration.block.empty?

      declaration.block.each do |nested|
        value = value_for(type, nested)
        configured = @layers.resolve(declared, nested.order)
        steps << step(rule, nested, Action::Set, type, nested.property, value, parent, configured, Layers::CONFIGURE, steps.size)
      end

      return unless action.add?

      set = declaration.block.map(&.property).to_set
      missing = type.properties.find { |name, property| !property.nullable && !set.includes?(name) }
      missing.try { |name, _| fail(declaration.value.position, "'#{type.name}' needs '#{name}'") }
    end

    # A target is a kind filter `add` brings along; a rule asking for another
    # kind can never place the annotation.
    private def check_targets(rule : Syntax::Rule, type : Domain::AnnotationType) : Nil
      return if type.targets.empty?

      rule.selectors.each do |selector|
        kinds = selector.compounds.last.filters.select { |filter| filter.is_a?(Filters::KindFilter) && filter.name != Filters::KindFilter::ANY }
        wrong = kinds.find { |filter| !type.targets.includes?(filter.name) } || next
        fail(wrong.position, "'#{type.name}' goes on #{type.targets.join(" or ")}, not #{wrong.name}")
      end
    end

    # `ui-route:type#order { path: "orders"; }`: every declaration sets a
    # property of the annotation the element names.
    private def configure(rule : Syntax::Rule, type : Domain::AnnotationType, declaration : Syntax::Declaration, order : ResolvedOrder, steps : Array(Step)) : Nil
      if VERBS.has_key?(declaration.property)
        fail(declaration.position, "'#{declaration.property}' goes on the member, not on '#{type.name}'; drop the element to place an annotation")
      end

      value = value_for(type, declaration)
      configured = @layers.resolve(order, declaration.order)
      steps << step(rule, declaration, Action::Set, type, declaration.property, value, nil, configured, Layers::CONFIGURE, steps.size)
    end

    # The annotation a rule edits: its selectors' last element, the same in
    # every selector of the list.
    private def element(rule : Syntax::Rule) : Domain::AnnotationType?
      lasts = rule.selectors.map(&.compounds.last)
      names = lasts.map(&.element).uniq
      fail(rule.position, "every selector of the list must edit the same annotation, or none") if names.size > 1

      name = names.first || return nil
      compound = lasts.first
      @types[name]? || fail(compound.position, "unknown annotation '#{name}'#{Diagnostics::Hint.for(name, @types.keys)}")
    end

    private def step(rule : Syntax::Rule, declaration : Syntax::Declaration, action : Action, type : Domain::AnnotationType,
                     property : String?, value : JSON::Any?, parent : Int32?, order : ResolvedOrder, phase : String, sequence : Int32) : Step
      Step.new(rule, declaration, action, type.pascal, Domain::Names.id(type.pascal), type.multiple, type.targets.map { |kind| Domain::Names.id(kind) },
        property, value, parent,
        @layers.value(order, phase), @layers.name(order, phase), sequence)
    end

    # The annotation an `add` or `remove` names.
    private def annotation_for(declaration : Syntax::Declaration) : Domain::AnnotationType
      unless VERBS.has_key?(declaration.property)
        fail(declaration.position, "'#{declaration.property}' can't be set on a member; use add or remove to place an annotation")
      end

      value = declaration.value
      fail(value.position, "expected an annotation, found #{value}") if value.literal?

      @types[value.text]? || fail(value.position, "unknown annotation '#{value.text}'")
    end

    # A property's value, checked against its declared type.
    private def value_for(type : Domain::AnnotationType, declaration : Syntax::Declaration) : JSON::Any
      property = type.properties[declaration.property]? ||
                 fail(declaration.position, "'#{type.name}' has no property '#{declaration.property}'#{Diagnostics::Hint.for(declaration.property, type.properties.keys)}")
      value = declaration.value
      fail(value.position, "expected a value, found '#{value.text}'; quote text, as in \"#{value.text}\"") if value.kind.name?
      fail(value.position, "'#{declaration.property}' can't be null") if value.kind.null? && !property.nullable

      given = LITERALS[value.kind]?
      if given && given != property.type
        fail(value.position, "'#{declaration.property}' takes a #{property.type}, not a #{given}")
      end

      value.to_json_any
    end

    # `add` and `remove` build what exists; every other declaration configures
    # it.
    private def phase(declaration : Syntax::Declaration?) : String
      declaration.nil? || VERBS.has_key?(declaration.property) ? Layers::BUILD : Layers::CONFIGURE
    end

    private def check(rule : Syntax::Rule) : Nil
      rule.selectors.each do |selector|
        check_kinds(selector)
        selector.compounds[0...-1].each do |compound|
          compound.element.try { fail(compound.position, "an annotation goes on the last compound, the member it sits on") }
        end
      end
    end

    # Kinds come from the metamodel; `:member` is any kind.
    private def check_kinds(selector : Syntax::Selector) : Nil
      selector.compounds.each { |compound| check_kinds(compound.filters) }
    end

    private def check_kinds(filters : Array(Filters::Filter)) : Nil
      filters.each do |filter|
        check_kinds(filter.filters) if filter.is_a?(Filters::ReferenceFilter)
        next unless filter.is_a?(Filters::KindFilter)
        next if filter.name == Filters::KindFilter::ANY || @kinds.includes?(filter.name)

        fail(filter.position, "unknown kind '#{filter.name}'#{Diagnostics::Hint.for(filter.name, @kinds)}")
      end
    end

    private def fail(position : Position, problem : String) : NoReturn
      raise Diagnostics::SheetError.new(position, problem)
    end
  end
end
