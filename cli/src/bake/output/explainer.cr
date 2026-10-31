module Bake::Output
  # Builds the answers to --why and --why-not from a run's trace.
  class Explainer
    WHY     = "why"
    WHY_NOT = "why-not"
    REMOVED = "removed"

    def initialize(@model : Domain::Model, @trace : Baking::Trace)
    end

    # Each value's history, newest first; only `subject`'s when given, empty
    # where the member has none. Every add of a multiple annotation stands,
    # until a removal.
    def why(selector : Syntax::Selector, subject : String? = nil) : Answer
      members = matching(selector).map do |member|
        entries = @trace.entries(member)
        values = if subject
                   [history(subject, entries.select(&.subject.==(subject)))]
                 else
                   entries.group_by(&.subject).map { |name, own| history(name, own) }
                 end

        MemberAnswer.new(member, values, [] of NameMisses)
      end

      Answer.new(WHY, selector, subject, members)
    end

    private def history(name : String, entries : Array(Baking::TraceEntry)) : ValueHistory
      standing = standing(entries)

      ValueHistory.new(name, entries.reverse.map_with_index { |entry, index| HistoryLine.new(index < standing, entry) })
    end

    # Why each member didn't get `subject`: the rules that add it and miss.
    # Without `subject`, every rule's misses, by the annotation each one
    # places.
    def why_not(selector : Syntax::Selector, subject : String? = nil) : Answer
      members = matching(selector).map do |member|
        names = subject ? [asked(member, subject)] : every_miss(member)

        MemberAnswer.new(member, [] of ValueHistory, names)
      end

      Answer.new(WHY_NOT, selector, subject, members)
    end

    private def asked(member : Domain::Member, subject : String) : NameMisses
      return asked_property(member, subject) if subject.includes?('.')

      rules = @trace.rules.select { |traced| places?(traced.rule, subject, only_adds: true) }

      NameMisses.new(subject, rules.size, rules.flat_map { |traced| misses(traced, member) })
    end

    # `ui-route.path`: the rules that set the property and miss. An element
    # rule whose selector matches still misses a member without the
    # annotation, since there is nothing to configure.
    private def asked_property(member : Domain::Member, subject : String) : NameMisses
      named, property = subject.split('.', 2)
      rules = @trace.rules.select { |traced| sets?(traced.rule, named, property) }
      misses = rules.flat_map do |traced|
        traced = traced.copy_with(order: traced.configure)
        found = misses(traced, member)
        next found unless found.empty? && edits?(traced.rule, named)

        filter = Filters::AnnotationFilter.new(named, traced.rule.position)
        next found if filter.matches?(member)

        [MissLine.new(traced.rule, traced.order, traced.rule.selectors.each_index.to_a, filter.failure(member))]
      end

      NameMisses.new(subject, rules.size, misses)
    end

    private def sets?(rule : Syntax::Rule, named : String, property : String) : Bool
      return rule.declarations.any?(&.property.==(property)) if edits?(rule, named)

      rule.declarations.any? do |declaration|
        declaration.property == Baking::Compiler::ADD && same?(declaration.value.text, named) &&
          declaration.block.any?(&.property.==(property))
      end
    end

    # The rule names the annotation as its element, to configure it.
    private def edits?(rule : Syntax::Rule, named : String) : Bool
      rule.selectors.first.compounds.last.element.try { |element| same?(element, named) } || false
    end

    private def same?(name : String, other : String) : Bool
      Domain::Names.id(name) == Domain::Names.id(other)
    end

    # Only the names with misses.
    private def every_miss(member : Domain::Member) : Array(NameMisses)
      placed = @trace.rules.flat_map { |traced| traced.rule.declarations.map { |declaration| Domain::Naming.kebab(Domain::Naming.pascal(declaration.value.text)) } }.uniq
      placed.compact_map do |name|
        rules = @trace.rules.select { |traced| places?(traced.rule, name) }
        misses = rules.flat_map { |traced| misses(traced, member) }
        NameMisses.new(name, rules.size, misses) unless misses.empty?
      end
    end

    private def places?(rule : Syntax::Rule, name : String, only_adds = false) : Bool
      rule.declarations.any? do |declaration|
        next false if only_adds && declaration.property != Baking::Compiler::ADD

        Domain::Naming.pascal(declaration.value.text) == Domain::Naming.pascal(name)
      end
    end

    private def misses(traced : Baking::TracedRule, member : Domain::Member) : Array(MissLine)
      traced.rule.misses(member).map { |index, failure| MissLine.new(traced.rule, traced.order, [index], failure) }
    end

    # How many of the newest entries still stand: one, or for a multiple
    # annotation every one since its last removal, that removal included.
    private def standing(entries : Array(Baking::TraceEntry)) : Int32
      return 1 unless entries.any?(&.multiple)

      newest_first = entries.reverse
      removal = newest_first.index { |entry| entry.verb == REMOVED }
      removal ? removal + 1 : newest_first.size
    end

    private def matching(selector : Syntax::Selector) : Array(Domain::Member)
      @model.members.select { |member| selector.matches?(member) }
    end
  end
end
