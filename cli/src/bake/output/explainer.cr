module Bake::Output
  # Answers inspect's question from a run's trace: each name's hits and, when
  # asked, its misses, in one list, newest first.
  class Explainer
    REMOVED = "removed"
    ADDED   = "added"
    # Lines an answer stops at, hits and misses together.
    LIMIT = 1000
    # A multiple annotation's instance index, `[0]` in `tag[0].label`.
    INSTANCE = /\[(\d+)\]\z/

    # `judged` holds how changing rules found the members when they ran: a
    # replay's trace, when misses are asked for.
    def initialize(@model : Domain::Model, @trace : Baking::Trace, @judged : Baking::Trace = @trace)
    end

    # Names come in the order they first changed, then the name asked about,
    # even without lines, then with misses those that only missed. `pseudo`
    # is the annotation the selector's pseudo-element names, narrowed to
    # `question.property` when given.
    #
    # It stops at `limit` lines: what's left isn't built, and a name cut short
    # loses its rule count, so it gets no note.
    def inspect(question : Question, members : Array(Domain::Member), pseudo : String?, limit : Int32 = LIMIT) : Answer
      property = question.property
      left = limit
      answers = [] of MemberAnswer
      members.each do |member|
        return Answer.new(question, answers, stopped: limit) if left <= 0

        hits = @trace.entries(member).group_by { |entry| name_of(member, entry) }.select { |name, _| asked?(name, pseudo, property) }
        names = hits.keys | asked_names(pseudo, property)
        names |= missed_names(member, pseudo, property) if question.misses
        kept = [] of NameAnswer
        names.each do |name|
          if left <= 0
            answers << MemberAnswer.new(member, kept)
            return Answer.new(question, answers, stopped: limit)
          end

          found = answer(member, name, hits[name]? || [] of Baking::TraceEntry, question.misses)
          found = found.copy_with(lines: found.lines.first(left), rules: nil) if found.lines.size > left
          left -= found.lines.size
          kept << found
        end
        answers << MemberAnswer.new(member, kept)
      end

      Answer.new(question, answers)
    end

    # The members a rule touched, each with the full history of every name it
    # touched, so its lines show winning or struck under what beat them; only
    # `property`'s when given.
    def inspect_rule(question : Question, rule : Syntax::Rule) : Answer
      members = @model.members.compact_map do |member|
        entries = @trace.entries(member).group_by { |entry| name_of(member, entry) }
        names = entries.keys.select { |name| entries[name].any?(&.rule.==(rule)) && (question.property.nil? || name == question.property) }
        next if names.empty?

        MemberAnswer.new(member, names.map { |name| answer(member, name, entries[name], false) })
      end

      Answer.new(question, members)
    end

    # The hits and, with misses, the rules that missed, sorted by where each
    # ran, newest first.
    private def answer(member : Domain::Member, name : String, entries : Array(Baking::TraceEntry), misses : Bool) : NameAnswer
      lines = history(name, entries)
      valued = name.includes?('.') || field?(name)
      return NameAnswer.new(name, has?(member, name), nil, lines, valued) unless misses

      rules, missed = misses_of(member, name)
      merged = (lines + missed).each_with_index.to_a.sort_by! { |line, index| {-rank(line), index} }.map(&.[0])

      NameAnswer.new(name, has?(member, name), rules, merged, valued)
    end

    # The newest first; overridden ones no longer stand.
    private def history(name : String, entries : Array(Baking::TraceEntry)) : Array(Line)
      standing = standing(name, entries)

      entries.reverse.map_with_index { |entry, index| HistoryLine.new(index < standing, entry).as(Line) }
    end

    private def rank(line : Line) : Int32
      case line
      in HistoryLine then line.entry.rank
      in MissLine    then line.rank
      end
    end

    # `tag[0].label`: a multiple annotation's property, by where its instance
    # stands when the run ends; any other name as the trace has it.
    private def name_of(member : Domain::Member, entry : Baking::TraceEntry) : String
      instance = entry.instance
      own, dot, property = entry.subject.partition('.')
      return entry.subject unless entry.multiple && instance && !dot.empty?

      index = member.annotations(Domain::Names.id(own)).index { |found| found.properties.object_id == instance }
      index ? "#{own}[#{index}].#{property}" : entry.subject
    end

    # Without a pseudo-element, every name; with one, its annotation and the
    # annotation's properties, or only the property asked for.
    private def asked?(name : String, pseudo : String?, property : String?) : Bool
      return true unless pseudo

      own, _, field = name.partition('.')
      return false unless same?(own.sub(INSTANCE, ""), pseudo)

      property ? same?(field, property) : true
    end

    private def asked_names(pseudo : String?, property : String?) : Array(String)
      return [] of String unless pseudo

      [property ? "#{pseudo}.#{property}" : pseudo]
    end

    # The names that only missed: annotations rules would have added and
    # fields they'd have set, or properties they'd have set on the one asked
    # about.
    private def missed_names(member : Domain::Member, pseudo : String?, property : String?) : Array(String)
      candidates = if pseudo.nil?
                     @trace.rules.flat_map { |traced| added(traced.rule) + fields(traced.rule) }.uniq
                   elsif property.nil?
                     instanced = instanced?(member, pseudo)
                     @trace.rules.flat_map { |traced| set_properties(traced.rule, pseudo, instanced) }.uniq.map { |own| "#{pseudo}.#{own}" }
                   else
                     [] of String
                   end

      candidates.reject { |name| misses_of(member, name)[1].empty? }
    end

    # The annotations a rule adds.
    private def added(rule : Syntax::Rule) : Array(String)
      return [] of String if rule.pseudo_element

      rule.declarations.select(&.property.==(Baking::Compiler::ADD)).map { |declaration| Domain::Naming.kebab(Domain::Naming.pascal(declaration.value.text)) }
    end

    # The member's own fields a rule sets: it ends at the member, and sets
    # rather than adds or removes.
    private def fields(rule : Syntax::Rule) : Array(String)
      return [] of String if rule.pseudo_element

      rule.declarations.map(&.property).reject { |property| Baking::Compiler::VERBS.has_key?(property) }
    end

    private def field?(name : String) : Bool
      @trace.rules.any? { |traced| fields(traced.rule).any? { |own| same?(own, name) } }
    end

    # The properties a rule sets on the annotation `named`: by editing it,
    # or unless `edits_only`, in the block of an add placing it.
    private def set_properties(rule : Syntax::Rule, named : String, edits_only : Bool = false) : Array(String)
      return rule.declarations.map(&.property).reject { |property| Baking::Compiler::VERBS.has_key?(property) } if edits?(rule, named)
      return [] of String if edits_only

      rule.declarations.flat_map do |declaration|
        next [] of String unless declaration.property == Baking::Compiler::ADD && same?(declaration.value.text, named)

        declaration.block.map(&.property)
      end
    end

    # How many rules would add or set `name`, and those that missed the member.
    private def misses_of(member : Domain::Member, name : String) : {Int32, Array(Line)}
      return property_misses(member, name) if name.includes?('.')

      field = field?(name)
      rules = @trace.rules.select { |traced| (field ? fields(traced.rule) : added(traced.rule)).any? { |own| same?(own, name) } }

      {rules.size, rules.flat_map { |traced| misses(traced, member, configure: false) }}
    end

    # `ui-route.path`: the rules that set the property and miss. An edit
    # whose selector matches still misses a member without the annotation,
    # since there is nothing to configure. An instance's property,
    # `tag[0].label`, counts only edits: an add would have placed an
    # instance of its own, a miss its annotation's line already shows.
    private def property_misses(member : Domain::Member, name : String) : {Int32, Array(Line)}
      named, property = name.split('.', 2)
      instance = named.matches?(INSTANCE)
      named = named.sub(INSTANCE, "")
      instance ||= instanced?(member, named)
      rules = @trace.rules.select { |traced| set_properties(traced.rule, named, instance).any? { |own| same?(own, property) } }
      found = rules.flat_map do |traced|
        traced = traced.copy_with(order: traced.configure)
        missed = misses(traced, member, configure: true)
        next missed unless missed.empty? && edits?(traced.rule, named)

        filter = Filters::AnnotationFilter.new(named, traced.rule.position)
        failure = @judged.lacking(traced.rule, member) { filter.failure(member) unless filter.matches?(member) }
        next missed unless failure

        [MissLine.new(traced.rule, traced.order, traced.rule.selectors.each_index.to_a, failure, @trace.rank(traced.rule, true)).as(Line)]
      end

      {rules.size, found}
    end

    # The member holds the annotation as instances, each set on its own.
    private def instanced?(member : Domain::Member, named : String) : Bool
      member.multiple?(Domain::Naming.camel(named))
    end

    # The rule ends at the annotation, `::name`, to configure it.
    private def edits?(rule : Syntax::Rule, named : String) : Bool
      rule.pseudo_element.try { |part| same?(part.name, named) } || false
    end

    # As the rule found the member when it ran.
    private def misses(traced : Baking::TracedRule, member : Domain::Member, configure : Bool) : Array(Line)
      found = @judged.misses(traced.rule, configure, member) || traced.rule.misses(member)
      rank = @trace.rank(traced.rule, configure)

      found.map { |index, failure| MissLine.new(traced.rule, traced.order, [index], failure, rank).as(Line) }
    end

    # Whether the member has the name when the run ends: the annotation, or
    # the annotation with the property set.
    private def has?(member : Domain::Member, name : String) : Bool
      return !member.field(name).nil? if field?(name)

      named, _, property = name.partition('.')
      entries = member.annotations(Domain::Names.id(named.sub(INSTANCE, "")))
      named.match(INSTANCE).try { |found| entries = [entries[found[1].to_i]?].compact }
      return !entries.empty? if property.empty?

      key = Domain::Naming.camel(property)
      entries.any? { |entry| entry.properties[key]?.try { |value| !value.raw.nil? } || false }
    end

    private def same?(name : String, other : String) : Bool
      Domain::Names.id(name) == Domain::Names.id(other)
    end

    # How many of the newest entries still stand: one, or for a multiple
    # annotation's own line every add since its last removal, that removal
    # included; a removal that changed nothing doesn't count. Its properties are per instance, so the newest set wins.
    private def standing(name : String, entries : Array(Baking::TraceEntry)) : Int32
      return 1 if name.includes?('.') || entries.none?(&.multiple)

      newest_first = entries.reverse
      removal = newest_first.index { |entry| entry.verb == REMOVED && !entry.unchanged }
      removal ? removal + 1 : newest_first.size
    end
  end
end
