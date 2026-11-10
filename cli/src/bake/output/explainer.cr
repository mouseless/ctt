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

    # `judged` holds how changing rules found the nodes when they ran: a
    # replay's trace, when misses are asked for.
    def initialize(@tree : Domain::Tree, @trace : Baking::Trace, @judged : Baking::Trace = @trace)
    end

    # Names come in the order they first changed, then the name asked about,
    # even without lines, then with misses those that only missed. `pseudo`
    # is the annotation the selector's pseudo-element names, narrowed to
    # `question.property` when given.
    #
    # It stops at `limit` lines: what's left isn't built, and a name cut short
    # loses its rule count, so it gets no note.
    def inspect(question : Question, nodes : Array(Domain::Node), pseudo : String?, limit : Int32 = LIMIT) : Answer
      property = question.property
      left = limit
      answers = [] of NodeAnswer
      nodes.each do |node|
        return Answer.new(question, answers, stopped: limit) if left <= 0

        named = @trace.entries(node).group_by { |entry| name_of(node, entry) }
        hits = named.select { |name, _| asked?(name, pseudo, property) }
        names = hits.keys | asked_names(pseudo, property)
        names |= missed_names(node, pseudo, property) if question.misses
        kept = [] of NameAnswer
        names.each do |name|
          if left <= 0
            answers << NodeAnswer.new(node, kept)
            return Answer.new(question, answers, stopped: limit)
          end

          found = answer(node, name, hits[name]? || [] of Baking::TraceEntry, question.misses)
          found = found.copy_with(lines: found.lines.first(left), rules: nil) if found.lines.size > left
          left -= found.lines.size
          kept << found
        end
        answers << NodeAnswer.new(node, kept)
      end

      Answer.new(question, answers)
    end

    # The nodes a rule touched, each with the full history of every name it
    # touched, so its lines show winning or struck under what beat them; only
    # `property`'s when given.
    def inspect_rule(question : Question, rule : Syntax::Rule) : Answer
      nodes = @tree.nodes.compact_map do |node|
        entries = @trace.entries(node).group_by { |entry| name_of(node, entry) }
        names = entries.keys.select do |name|
          entries[name].any?(&.rule.==(rule)) && (question.property.nil? || name == question.property)
        end
        next if names.empty?

        NodeAnswer.new(node, names.map { |name| answer(node, name, entries[name], false) })
      end

      Answer.new(question, nodes)
    end

    # The hits and, with misses, the rules that missed, sorted by where each
    # ran, newest first.
    private def answer(
      node : Domain::Node,
      name : String,
      entries : Array(Baking::TraceEntry),
      misses : Bool,
    ) : NameAnswer
      lines = history(name, entries)
      edited = name.includes?('.') || (attribute?(node, name) && !node.kind.mark?(name) && !node.kind.node?(name))
      return NameAnswer.new(name, has?(node, name), nil, lines, edited) unless misses

      rules, missed = misses_of(node, name)
      merged = (lines + missed).each_with_index.to_a.sort_by! { |line, index| {-rank(line), index} }.map(&.[0])

      NameAnswer.new(name, has?(node, name), rules, merged, edited)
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
    private def name_of(node : Domain::Node, entry : Baking::TraceEntry) : String
      instance = entry.instance
      own, dot, property = entry.subject.partition('.')
      return entry.subject unless entry.multiple && instance && !dot.empty?

      index = node.annotations(Domain::Names.id(own)).index { |found| found.properties.object_id == instance }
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
    private def missed_names(node : Domain::Node, pseudo : String?, property : String?) : Array(String)
      candidates = if pseudo.nil?
                     given = @trace.rules.flat_map { |traced| fields(traced.rule) + in_blocks(traced.rule, node) }
                     added = @trace.rules.flat_map { |traced| added(traced.rule) }
                     (added + given.select { |name| node.kind.field(name) }).uniq
                   elsif property.nil?
                     instanced = instanced?(node, pseudo)
                     properties = @trace.rules.flat_map { |traced| set_properties(traced.rule, pseudo, instanced) }
                     properties.uniq.map { |own| "#{pseudo}.#{own}" }
                   else
                     [] of String
                   end

      candidates.reject { |name| misses_of(node, name)[1].empty? }
    end

    # The annotations a rule adds.
    private def added(rule : Syntax::Rule) : Array(String)
      return [] of String if rule.pseudo_element

      adds = rule.declarations.select(&.property.==(Baking::Compiler::ADD))
      adds.map { |declaration| Domain::Naming.kebab(Domain::Naming.pascal(declaration.value.text)) }
    end

    # The node's own fields a rule sets: it ends at the node, and sets
    # rather than adds or removes.
    private def fields(rule : Syntax::Rule) : Array(String)
      return [] of String if rule.pseudo_element

      set_by(rule)
    end

    # What a rule's child node blocks give the node, when it's the child
    # node an attribute holds: `child: { path: "x"; }` gives `path`.
    private def in_blocks(rule : Syntax::Rule, node : Domain::Node) : Array(String)
      attribute = node.attribute || return [] of String

      rule.declarations.flat_map do |declaration|
        next [] of String unless declaration.value.kind.block? && same?(declaration.property, attribute)

        declaration.block.map(&.property)
      end
    end

    # An attribute of the node's kind, or one a rule sets.
    private def attribute?(node : Domain::Node, name : String) : Bool
      !node.kind.field(name).nil? || field?(name)
    end

    # What a rule's declarations set rather than add or remove.
    private def set_by(rule : Syntax::Rule) : Array(String)
      rule.declarations.map(&.property).reject { |property| Baking::Compiler::VERBS.has_key?(property) }
    end

    private def field?(name : String) : Bool
      @trace.rules.any? { |traced| fields(traced.rule).any? { |own| same?(own, name) } }
    end

    # The properties a rule sets on the annotation `named`: by editing it,
    # or unless `edits_only`, in the block of an add placing it.
    private def set_properties(rule : Syntax::Rule, named : String, edits_only : Bool = false) : Array(String)
      return set_by(rule) if edits?(rule, named)
      return [] of String if edits_only

      rule.declarations.flat_map do |declaration|
        next [] of String unless declaration.property == Baking::Compiler::ADD && same?(declaration.value.text, named)

        declaration.block.map(&.property)
      end
    end

    # How many rules would add or set `name`, and those that missed the node.
    private def misses_of(node : Domain::Node, name : String) : {Int32, Array(Line)}
      return property_misses(node, name) if name.includes?('.')

      field = attribute?(node, name)
      rules = @trace.rules.select do |traced|
        (field ? fields(traced.rule) : added(traced.rule)).any? { |own| same?(own, name) }
      end
      missed = rules.flat_map { |traced| misses(traced, node, configure: false) }
      owner = node.owner
      return {rules.size, missed} unless field && owner

      # A block gives a child node its attributes when its rule hits the owner.
      blocks = @trace.rules.select { |traced| in_blocks(traced.rule, node).any? { |own| same?(own, name) } }

      configured = blocks.flat_map do |traced|
        misses(traced.copy_with(order: traced.configure), owner, configure: false)
      end

      {rules.size + blocks.size, missed + configured}
    end

    # `ui-route.path`: the rules that set the property and miss. An edit
    # whose selector matches still misses a node without the annotation,
    # since there is nothing to configure. An instance's property,
    # `tag[0].label`, counts only edits: an add would have placed an
    # instance of its own, a miss its annotation's line already shows.
    private def property_misses(node : Domain::Node, name : String) : {Int32, Array(Line)}
      named, property = name.split('.', 2)
      instance = named.matches?(INSTANCE)
      named = named.sub(INSTANCE, "")
      instance ||= instanced?(node, named)
      rules = @trace.rules.select do |traced|
        set_properties(traced.rule, named, instance).any? { |own| same?(own, property) }
      end
      found = rules.flat_map do |traced|
        traced = traced.copy_with(order: traced.configure)
        missed = misses(traced, node, configure: true)
        next missed unless missed.empty? && edits?(traced.rule, named)

        filter = Filters::AnnotationFilter.new(named, traced.rule.position)
        failure = @judged.lacking(traced.rule, node) { filter.failure(node) unless filter.matches?(node) }
        next missed unless failure

        [MissLine.new(
          traced.rule,
          traced.order,
          traced.rule.selectors.each_index.to_a,
          failure,
          @trace.rank(traced.rule, true),
        ).as(Line)]
      end

      {rules.size, found}
    end

    # The node holds the annotation as instances, each set on its own.
    private def instanced?(node : Domain::Node, named : String) : Bool
      node.multiple?(Domain::Naming.camel(named))
    end

    # The rule ends at the annotation, `::name`, to configure it.
    private def edits?(rule : Syntax::Rule, named : String) : Bool
      rule.pseudo_element.try { |part| same?(part.name, named) } || false
    end

    # As the rule found the node when it ran.
    private def misses(traced : Baking::TracedRule, node : Domain::Node, configure : Bool) : Array(Line)
      found = @judged.misses(traced.rule, configure, node) || traced.rule.misses(node)
      rank = @trace.rank(traced.rule, configure)

      found.map { |index, failure| MissLine.new(traced.rule, traced.order, [index], failure, rank).as(Line) }
    end

    # Whether the node has the name when the run ends: the annotation, or
    # the annotation with the property set.
    private def has?(node : Domain::Node, name : String) : Bool
      return Filters::FieldFilter.truthy?(node.field(name)) if node.kind.mark?(name)
      return !node.field(name).nil? if attribute?(node, name)

      named, _, property = name.partition('.')
      entries = node.annotations(Domain::Names.id(named.sub(INSTANCE, "")))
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
