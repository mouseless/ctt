module Bake
  class Baker
    ANNOTATIONS = "annotations"
    ADD         = "add"
    REMOVE      = "remove"
    VERBS       = {ADD => "added", REMOVE => "removed"}

    def initialize(@sheets : Array(Sheet), @model : Model, @trace : Trace)
    end

    def run : Nil
      defined = @sheets.flat_map(&.annotations).map(&.name).to_set
      @model.members.each { |member| @trace.start(member) }
      @sheets.each do |sheet|
        sheet.targets.each { |target| apply_target(target, defined) }
      end
    end

    private def apply_target(target : Target, defined : Set(String)) : Nil
      raise SheetError.new(target.position, "'#{target.kind}' is not supported yet") unless target.kind == ANNOTATIONS

      target.rules.each { |rule| apply_rule(rule, defined) }
    end

    private def apply_rule(rule : Rule, defined : Set(String)) : Nil
      check(rule, defined)
      @trace.rules << rule
      @model.members.select { |member| rule.matches?(member) }.each do |member|
        rule.declarations.each { |declaration| apply_declaration(declaration, member, rule) }
      end
    end

    private def check(rule : Rule, defined : Set(String)) : Nil
      if rule.selectors.any?(&.compounds.last.element)
        raise SheetError.new(rule.position, "editing an annotation is not supported yet")
      end
      rule.declarations.each do |declaration|
        unless VERBS.has_key?(declaration.property)
          raise SheetError.new(declaration.position,
            "'#{declaration.property}' can't be set on a member; use add or remove to place an annotation")
        end
        unless defined.includes?(declaration.value)
          raise SheetError.new(declaration.value_position, "unknown annotation '#{declaration.value}'")
        end
      end
    end

    private def apply_declaration(declaration : Declaration, member : Member, rule : Rule) : Nil
      name = Naming.pascal(declaration.value)
      if declaration.property == ADD
        member.add(Annotation.new(name))
      else
        member.remove(name)
      end
      @trace.log(member, TraceEntry.new(VERBS[declaration.property], declaration.value, rule))
    end
  end
end
