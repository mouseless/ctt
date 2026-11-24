module Ctt::Output
  class Explainer
    LIMIT   = 1000
    EMPTIED = {"[]", "null"}

    def initialize(
      @tree : Domain::Tree,
      @trace : Transforming::Trace,
      @judged : Transforming::Trace = @trace,
      @customs = {} of String => Syntax::CustomSetting,
    )
    end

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

      missed = rules.flat_map { |traced| misses(traced, node, entry.field) }

      NameAnswer.new(name, has, rules.size, merged(lines, missed), true)
    end

    private def names_key?(rule : Syntax::Rule?, key : String) : Bool
      places = rule.try(&.declarations.compact_map(&.place).select(&.entries)) || return true
      return true if places.empty?

      rule.not_nil!.declarations.any? do |declaration|
        place = declaration.place || next false
        written = declaration.value.key
        place.key.nil? || place.key.try(&.key?(key)) || written.try { |named| named.kind.call? || named.text == key }
      end
    end

    private def touches?(declaration : Syntax::Declaration, key : String) : Bool
      return true unless declaration.value.kind.entry?

      declaration.values.any? { |value| value.args.first.kind.call? || value.args.first.text == key }
    end

    private def keyed(traced : Transforming::TraceEntry, key : String) : Transforming::TraceEntry?
      return nil unless names_key?(traced.rule, key)

      value = traced.value.try { |text| JSON.parse(text) } || return traced
      hash = value.as_h? || return traced
      return traced if hash.empty?

      hash[key]?.try { |held| traced.copy_with(value: held.to_json) }
    end

    def inspect_rule(
      question : Question,
      traced : Transforming::TracedRule,
      nodes : Array(Domain::Node),
      limit : Int32 = LIMIT,
      misses_on : Array(Domain::Node)? = nil,
    ) : Answer
      left = limit
      answers = [] of NodeAnswer
      nodes.each do |node|
        return Answer.new(question, answers, stopped: limit) if left <= 0

        explained = misses_on.nil? || misses_on.includes?(node)
        names = given(traced.rule).uniq.select { |name| node.node_type.field(name) }
        found = names.map { |name| rule_name(node, name, traced, explained) }.reject(&.lines.empty?)
        next if found.empty?

        kept = [] of NameAnswer
        found.each do |answered|
          if answered.lines.size > left
            kept << answered.copy_with(lines: answered.lines.first(left), rules: nil) if left > 0
            answers << NodeAnswer.new(node, kept, explained)

            return Answer.new(question, answers, stopped: limit)
          end

          left -= answered.lines.size
          kept << answered
        end

        answers << NodeAnswer.new(node, kept, explained)
      end

      Answer.new(question, answers)
    end

    private def rule_name(
      node : Domain::Node,
      name : String,
      traced : Transforming::TracedRule,
      explained : Bool,
    ) : NameAnswer
      entries = @trace.entries(node).select { |entry| Domain::Naming.same?(entry.subject, name) }
      touched = entries.any? { |entry| entry.rule == traced.rule } ? entries : [] of Transforming::TraceEntry
      found = answer(node, name, touched, false)
      return found unless explained

      found.copy_with(lines: merged(found.lines, misses(traced, node, name)))
    end

    private def custom(node : Domain::Node, name : String, entries : Array(Transforming::TraceEntry)) : NameAnswer
      return NameAnswer.new(name, true, nil, history(entries, false, false), true) unless entries.empty?

      holder = node.owner
      while holder
        if holder.custom.has_key?(name)
          held = @trace.entries(holder).select(&.subject.==(name))

          return NameAnswer.new(name, true, nil, history(held, false, false), true, inherited_from: holder)
        end

        holder = holder.owner
      end

      setting = @customs[name]? || return NameAnswer.new(name, false, nil, [] of Line, true)
      value = Transforming::CustomProperties.json(setting.values).to_json
      entry = Transforming::TraceEntry.new(Transforming::Change::Edit, name, nil, nil, [0], value,
        config: setting.position)

      NameAnswer.new(name, true, nil, [HistoryLine.new(true, entry).as(Line)], true, from_config: true)
    end

    private def answer(
      node : Domain::Node,
      name : String,
      entries : Array(Transforming::TraceEntry),
      misses : Bool,
    ) : NameAnswer
      return custom(node, name, entries) if Domain::Naming.custom?(name)

      field = node.node_type.field(name)
      unless field
        lines = misses ? skipped_for_lacking(node, name) : [] of Line

        return NameAnswer.new(name, false, misses ? lines.size : nil, lines, declared: false)
      end

      values = node.node_type.collection?(field)
      entries = [Transforming::Trace.init(name, node.field(name))].compact if entries.empty?
      lines = history(entries, values || node.node_type.list?(field), values)
      edited = !node.node_type.mark?(name) && !node.node_type.node?(name)
      return NameAnswer.new(name, has?(node, name), nil, lines, edited) unless misses

      rules, missed = misses_of(node, name)

      NameAnswer.new(name, has?(node, name), rules, merged(lines, missed), edited)
    end

    private def merged(lines : Array(Line), missed : Array(Line)) : Array(Line)
      (lines + missed).each_with_index.to_a.sort_by! { |line, index| {-rank(line), index} }.map(&.[0])
    end

    private def history(entries : Array(Transforming::TraceEntry), list : Bool, values : Bool) : Array(Line)
      newest = entries.reverse
      last = list ? newest.index { |entry| last_write?(entry, values) } || newest.size - 1 : 0

      newest.map_with_index { |entry, index| HistoryLine.new(index <= last, entry).as(Line) }
    end

    private def last_write?(entry : Transforming::TraceEntry, values : Bool) : Bool
      EMPTIED.includes?(entry.value) || (values && entry.change.edit?)
    end

    private def rank(line : Line) : Int32
      case line
      in HistoryLine then line.entry.rank
      in MissLine    then line.rank
      end
    end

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

    private def misses_of(node : Domain::Node, name : String) : {Int32, Array(Line)}
      rules = @trace.rules.select do |traced|
        given(traced.rule).any? { |own| Domain::Naming.same?(own, name) } && traced.rule.tries_node_type?(node)
      end

      {rules.size, rules.flat_map { |traced| misses(traced, node, name) }}
    end

    private def skipped_for_lacking(node : Domain::Node, name : String) : Array(Line)
      holders = @tree.schema.try(&.node_types.values.select(&.field(name)).map(&.keyword)) || [] of String
      return [] of Line if holders.empty?

      @trace.rules.compact_map do |traced|
        rule = traced.rule
        next unless given(rule).any? { |own| Domain::Naming.same?(own, name) }
        next unless rule.tries_node_type?(node) && rule.matches?(node)

        index = rule.selectors.index!(&.matches?(node))
        MissLine.new(rule, traced.order, [index], elsewhere(name, holders, node), @trace.rank(rule, name)).as(Line)
      end
    end

    private def elsewhere(name : String, holders : Array(String), node : Domain::Node) : Selectors::Miss
      miss = Selectors::Miss.new.value(name).text(" is on ")
      holders.each_with_index do |holder, at|
        miss.text(at == holders.size - 1 ? " and " : ", ") if at > 0
        miss.value(holder)
      end

      miss.text(", not ").value(node.node_type.keyword)
    end

    private def misses(traced : Transforming::TracedRule, node : Domain::Node, name : String) : Array(Line)
      found = @judged.misses(traced.rule, node) || traced.rule.misses(node)
      rank = @trace.rank(traced.rule, name)

      found.map { |index, failure| MissLine.new(traced.rule, traced.order, [index], failure, rank).as(Line) }
    end

    private def has?(node : Domain::Node, name : String) : Bool
      return Selectors::AttributeSelector.truthy?(node, name) if node.node_type.mark?(name)

      !node.field(name).nil?
    end
  end
end
