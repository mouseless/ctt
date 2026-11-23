module Ctt::Output
  # Answers inspect's question from a run's trace: each attribute's hits and,
  # when asked, its misses, in one list, newest first.
  class Explainer
    REMOVED = "removed"
    ADDED   = "added"
    # Lines an answer stops at, hits and misses together.
    LIMIT = 1000

    # `judged` holds how changing rules found the nodes when they ran: a
    # replay's trace, when misses are asked for.
    def initialize(@tree : Domain::Tree, @trace : Transforming::Trace, @judged : Transforming::Trace = @trace)
    end

    # Names come in the order they first changed, then the one asked about,
    # even without lines, then with misses those that only missed. `pseudo`
    # is the attribute the selector's pseudo-node names.
    #
    # It stops at `limit` lines: what's left isn't built, and a name cut short
    # loses its rule count, so it gets no note.
    def inspect(
      question : Question,
      nodes : Array(Domain::Node),
      pseudo : String?,
      limit : Int32 = LIMIT,
      entries : Array(Entry) = [] of Entry,
      misses_on : Array(Domain::Node)? = nil,
    ) : Answer
      asked = pseudo
      left = limit
      answers = [] of NodeAnswer
      nodes.each do |node|
        return Answer.new(question, answers, stopped: limit) if left <= 0

        misses = question.misses && (misses_on.nil? || misses_on.includes?(node))
        hits = @trace.entries(node).group_by(&.subject).select { |name, _| asked?(name, asked) }
        names = hits.keys | (asked ? [asked] : [] of String)
        names |= missed_names(node, asked) if misses
        kept = [] of NameAnswer
        names.each do |name|
          if left <= 0
            answers << NodeAnswer.new(node, kept, misses)

            return Answer.new(question, answers, stopped: limit)
          end

          found = answer(node, name, hits[name]? || [] of Transforming::TraceEntry, misses)
          if found.lines.size > left
            kept << found.copy_with(lines: found.lines.first(left), rules: nil)
            answers << NodeAnswer.new(node, kept, misses)

            return Answer.new(question, answers, stopped: limit)
          end

          left -= found.lines.size
          kept << found
        end

        answers << NodeAnswer.new(node, kept, misses)
      end

      entries.group_by(&.node).each do |node, of_node|
        misses = question.misses && (misses_on.nil? || misses_on.includes?(node))
        answers << NodeAnswer.new(node, of_node.map { |entry| entry_answer(entry, misses) }, misses)
      end

      Answer.new(question, answers)
    end

    # A hash's entry, `texts > #greeting`, as one value: the hash's changes
    # that touched its key, each line holding the key's value then, and
    # those that emptied or removed the hash; with misses, the hash's rules
    # that would touch the key.
    private def entry_answer(entry : Entry, misses : Bool) : NameAnswer
      node = entry.node
      touched = @trace.entries(node).select { |traced| Domain::Naming.same?(traced.subject, entry.field) }
      lines = history(touched.compact_map { |traced| keyed(traced, entry.key) }, false, false)
      name = "#{Domain::Naming.kebab(entry.field)} > ##{Domain::Naming.selector_name(entry.key)}"
      has = node.json[entry.field]?.try(&.as_h?).try(&.has_key?(entry.key)) || false
      return NameAnswer.new(name, has, nil, lines, true) unless misses

      rules = @trace.rules.select do |traced|
        traced.rule.tries_node_type?(node) && traced.rule.declarations.any? do |declaration|
          Domain::Naming.same?(declaration.property, entry.field) && touches?(declaration, entry.key)
        end
      end

      NameAnswer.new(name, has, rules.size, merged(lines, rules.flat_map { |traced| misses(traced, node) }), true)
    end

    # A declaration naming the key, or giving the hash whole; a key a call
    # gives may be any.
    private def touches?(declaration : Syntax::Declaration, key : String) : Bool
      return true unless declaration.value.kind.entry?

      declaration.values.any? { |value| value.args.first.kind.call? || value.args.first.text == key }
    end

    private def keyed(traced : Transforming::TraceEntry, key : String) : Transforming::TraceEntry?
      value = traced.value.try { |text| JSON.parse(text) } || return traced
      hash = value.as_h? || return traced
      return traced if hash.empty?

      hash[key]?.try { |held| traced.copy_with(value: held.to_json) }
    end

    # The nodes a rule touched, each with the full history of every name it
    # touched, so its lines show winning or struck under what beat them.
    def inspect_rule(question : Question, rule : Syntax::Rule) : Answer
      nodes = @tree.nodes.compact_map do |node|
        entries = @trace.entries(node).group_by(&.subject)
        names = entries.keys.select do |name|
          entries[name].any?(&.rule.==(rule))
        end
        next if names.empty?

        NodeAnswer.new(node, names.map { |name| answer(node, name, entries[name], false) })
      end

      Answer.new(question, nodes)
    end

    def inspect_rule_misses(
      question : Question,
      rule_parts : Array(Transforming::TracedRule),
      nodes : Array(Domain::Node),
      limit : Int32 = LIMIT,
      misses_on : Array(Domain::Node)? = nil,
    ) : Answer
      left = limit
      answers = [] of NodeAnswer
      nodes.each do |node|
        return Answer.new(question, answers, stopped: limit) if left <= 0

        explained = misses_on.nil? || misses_on.includes?(node)
        names = rule_parts.flat_map { |traced| given(traced.rule) }.uniq.select { |name| node.node_type.field(name) }
        found = names.map { |name| rule_name(node, name, rule_parts, explained) }.reject(&.lines.empty?)
        next if found.empty?

        left -= found.sum(&.lines.size)
        answers << NodeAnswer.new(node, found, explained)
      end

      Answer.new(question, answers)
    end

    private def rule_name(
      node : Domain::Node,
      name : String,
      rule_parts : Array(Transforming::TracedRule),
      explained : Bool,
    ) : NameAnswer
      own = rule_parts.map(&.rule)
      entries = @trace.entries(node).select { |entry| Domain::Naming.same?(entry.subject, name) }
      touched = entries.any? { |entry| own.includes?(entry.rule) } ? entries : [] of Transforming::TraceEntry
      found = answer(node, name, touched, false)
      return found unless explained

      giving = rule_parts.select { |traced| given(traced.rule).any? { |given| Domain::Naming.same?(given, name) } }

      found.copy_with(lines: merged(found.lines, giving.flat_map { |traced| misses(traced, node) }))
    end

    # A list's value once `empty` or `none` gave it, as a line records it.
    EMPTIED = {"[]", "null"}

    # A mark or a child node is added, any other attribute edited.
    private def answer(
      node : Domain::Node,
      name : String,
      entries : Array(Transforming::TraceEntry),
      misses : Bool,
    ) : NameAnswer
      field = node.node_type.field(name)
      unless field
        lines = misses ? skipped_for_lacking(node, name) : [] of Line

        return NameAnswer.new(name, false, misses ? lines.size : nil, lines, declared: false)
      end

      values = node.node_type.items.has_key?(field)
      lines = history(entries, values || node.node_type.list?(field), values)
      edited = !node.node_type.mark?(name) && !node.node_type.node?(name)
      return NameAnswer.new(name, has?(node, name), nil, lines, edited) unless misses

      rules, missed = misses_of(node, name)

      NameAnswer.new(name, has?(node, name), rules, merged(lines, missed), edited)
    end

    private def merged(lines : Array(Line), missed : Array(Line)) : Array(Line)
      (lines + missed).each_with_index.to_a.sort_by! { |line, index| {-rank(line), index} }.map(&.[0])
    end

    # The newest first; only it stands, the rest overridden. On a list,
    # every add since it was last emptied or removed stands, that too, and on
    # a list of values every change since it was last given.
    private def history(entries : Array(Transforming::TraceEntry), list : Bool, values : Bool) : Array(Line)
      newest = entries.reverse
      last = list ? newest.index { |entry| last_write?(entry, values) } || newest.size - 1 : 0

      newest.map_with_index { |entry, index| HistoryLine.new(index <= last, entry).as(Line) }
    end

    private def last_write?(entry : Transforming::TraceEntry, values : Bool) : Bool
      EMPTIED.includes?(entry.value) || (values && entry.verb == Transforming::Trace::EDITED)
    end

    private def rank(line : Line) : Int32
      case line
      in HistoryLine then line.entry.rank
      in MissLine    then line.rank
      end
    end

    # Every name, or only the one asked about.
    private def asked?(name : String, asked : String?) : Bool
      asked.nil? || Domain::Naming.same?(name, asked)
    end

    private def missed_names(node : Domain::Node, asked : String?) : Array(String)
      given = @trace.rules.flat_map { |traced| given(traced.rule) }
      candidates = given.select { |name| asked?(name, asked) }.uniq

      candidates.reject do |name|
        node.node_type.field(name) ? misses_of(node, name)[1].empty? : skipped_for_lacking(node, name).empty?
      end
    end

    private def given(rule : Syntax::Rule) : Array(String)
      rule.declarations.map(&.property)
    end

    # How many rules would give `name` to a node of this node type, and those
    # that missed the node; a rule naming another node type never tries it.
    private def misses_of(node : Domain::Node, name : String) : {Int32, Array(Line)}
      rules = @trace.rules.select do |traced|
        given(traced.rule).any? { |own| Domain::Naming.same?(own, name) } && traced.rule.tries_node_type?(node)
      end

      {rules.size, rules.flat_map { |traced| misses(traced, node) }}
    end

    private def skipped_for_lacking(node : Domain::Node, name : String) : Array(Line)
      holders = @tree.schema.try(&.node_types.values.select(&.field(name)).map(&.keyword)) || [] of String
      return [] of Line if holders.empty?

      @trace.rules.compact_map do |traced|
        rule = traced.rule
        next unless given(rule).any? { |own| Domain::Naming.same?(own, name) }
        next unless rule.tries_node_type?(node) && rule.matches?(node)

        index = rule.selectors.index!(&.matches?(node))
        MissLine.new(rule, traced.order, [index], elsewhere(name, holders, node), @trace.rank(rule)).as(Line)
      end
    end

    # "marked is on parent, not child"
    private def elsewhere(name : String, holders : Array(String), node : Domain::Node) : Selectors::Miss
      miss = Selectors::Miss.new.value(name).text(" is on ")
      holders.each_with_index do |holder, at|
        miss.text(at == holders.size - 1 ? " and " : ", ") if at > 0
        miss.value(holder)
      end

      miss.text(", not ").value(node.node_type.keyword)
    end

    # As the rule found the node when it ran.
    private def misses(traced : Transforming::TracedRule, node : Domain::Node) : Array(Line)
      found = @judged.misses(traced.rule, node) || traced.rule.misses(node)
      rank = @trace.rank(traced.rule)

      found.map { |index, failure| MissLine.new(traced.rule, traced.order, [index], failure, rank).as(Line) }
    end

    private def has?(node : Domain::Node, name : String) : Bool
      return Selectors::AttributeSelector.truthy?(node, name) if node.node_type.mark?(name)

      !node.field(name).nil?
    end
  end
end
