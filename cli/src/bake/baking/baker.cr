module Bake::Baking
  # One declaration of one rule, placed by its order.
  record Edit, rule : Syntax::Rule, declaration : Syntax::Declaration, value : Int64, order : String, sequence : Int32

  class Baker
    ANNOTATIONS = "annotations"
    ADD         = "add"
    REMOVE      = "remove"
    VERBS       = {ADD => "added", REMOVE => "removed"}
    DOMAIN_RUN  = "-"

    def initialize(@bundle : Loading::Bundle, @model : Domain::Model, @trace : Trace, @layers : Layers, @defaults : Hash(String, Syntax::OrderSpec))
    end

    # Edits apply by order, then in the order they were written; each sees
    # what earlier ones did.
    def run : Nil
      defined = @bundle.definitions.map(&.name).to_set
      @model.members.each { |member| @trace.start(member) }
      edits = [] of Edit
      @bundle.targets.each { |target| collect(target, defined, edits) }
      edits.sort_by! { |edit| {edit.value, edit.sequence} }
      edits.each { |edit| apply(edit) }
    end

    private def collect(target : Syntax::Target, defined : Set(String), edits : Array(Edit)) : Nil
      raise Diagnostics::SheetError.new(target.position, "'#{target.kind}' is not supported yet") unless target.kind == ANNOTATIONS
      base = @layers.resolve(@layers.resolve(Layers::BUILT_IN, @defaults[target.kind]?), target.order)
      target.rules.each do |rule|
        check(rule, defined)
        order = @layers.resolve(base, rule.order)
        @trace.rules << TracedRule.new(rule, @layers.name(DOMAIN_RUN, order, extension(rule.declarations.first?)))
        rule.declarations.each do |declaration|
          declared = @layers.resolve(order, declaration.order)
          extension = extension(declaration)
          edits << Edit.new(rule, declaration, @layers.value(declared, extension), @layers.name(DOMAIN_RUN, declared, extension), edits.size)
        end
      end
    end

    # `add` and `remove` place things; every other declaration edits.
    private def extension(declaration : Syntax::Declaration?) : String
      declaration.nil? || VERBS.has_key?(declaration.property) ? Layers::EXTENSIONS.first : Layers::EXTENSIONS.last
    end

    private def apply(edit : Edit) : Nil
      @model.members.select { |member| edit.rule.matches?(member) }.each do |member|
        apply_declaration(edit, member)
      end
    end

    private def check(rule : Syntax::Rule, defined : Set(String)) : Nil
      if rule.selectors.any?(&.compounds.last.element)
        raise Diagnostics::SheetError.new(rule.position, "editing an annotation is not supported yet")
      end
      rule.declarations.each do |declaration|
        unless VERBS.has_key?(declaration.property)
          raise Diagnostics::SheetError.new(declaration.position,
            "'#{declaration.property}' can't be set on a member; use add or remove to place an annotation")
        end
        unless defined.includes?(declaration.value)
          raise Diagnostics::SheetError.new(declaration.value_position, "unknown annotation '#{declaration.value}'")
        end
      end
    end

    private def apply_declaration(edit : Edit, member : Domain::Member) : Nil
      declaration = edit.declaration
      name = Domain::Naming.pascal(declaration.value)
      if declaration.property == ADD
        member.add(Domain::Annotation.new(name))
      else
        member.remove(name)
      end
      paths = edit.rule.selectors.each_index.select { |index| edit.rule.selectors[index].matches?(member) }.to_a
      @trace.log(member, TraceEntry.new(VERBS[declaration.property], declaration.value, edit.rule, edit.order, paths))
    end
  end
end
