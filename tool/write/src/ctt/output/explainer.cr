module Ctt::Output
  class Explainer
    LIMIT   = 1000
    EMPTIED = {"[]", "null"}

    def initialize(
      @tree : Trees::Tree, @history : Transforming::History,
      @judged : Transforming::History = @history,
      @custom_attributes = {} of String => Syntax::CustomAttribute,
      @kind = Syntax::RulesKind::Source,
    )
    end

    def inspect(
      question : Diagnostics::Question, nodes : Array(Trees::Node), pseudo : String?,
      limit : Int32 = LIMIT,
      entries : Array(Trees::Attachment) = [] of Trees::Attachment,
      misses_on : Array(Trees::Node)? = nil,
    ) : Answer
      asked = pseudo
      answers, stopped = limited(nodes, limit) do |node|
        misses = question.misses && (misses_on.nil? || misses_on.includes?(node))
        hits = own_entries(node).group_by(&.subject).select { |name, _| asked?(name, asked) }
        names = hits.keys | (asked ? [asked] : [] of String)
        names |= missed_names(node, asked) if misses
        found = names.map { |name| answer(node, name, hits[name]? || [] of Transforming::HistoryLine, misses) }

        {found, misses}
      end
      return Answer.new(question, answers, stopped: limit) if stopped

      entries.group_by(&.anchor).each do |node, of_node|
        misses = question.misses && (misses_on.nil? || misses_on.includes?(node))
        answers << NodeAnswer.new(node, of_node.map { |entry| entry_answer(entry, misses) }, misses)
      end

      Answer.new(question, answers)
    end

    def inspect_map(
      question : Diagnostics::Question, nodes : Array(Trees::Node), pseudo : String?,
      limit : Int32 = LIMIT,
      misses_on : Array(Trees::Node)? = nil,
    ) : Answer
      answers, stopped = limited(nodes, limit) do |node|
        misses = question.misses && (misses_on.nil? || misses_on.includes?(node))
        mapped = attached(node).group_by(&.subject)
        mapped.select! { |name, _| asked?(name, pseudo) }
        names = mapped.keys | (pseudo ? [pseudo] : [] of String)
        names |= missed_names(node, pseudo) if misses
        found = names.map { |name| map_answer(node, name, mapped[name]? || [] of Transforming::HistoryLine, misses) }

        {found, misses}
      end

      stopped ? Answer.new(question, answers, stopped: limit) : Answer.new(question, answers)
    end

    private def loaded?(node : Trees::Node) : Bool
      !@kind.target? || node.attachment.nil?
    end

    private def unattached?(node : Trees::Node, attribute : Attributes::Attribute) : Bool
      return false unless @kind.target? && attribute.attribute_type.node_type?
      return false if attribute.collection.single?

      node.attachments(attribute.key).try(&.empty?) != false
    end

    private def untouched?(node : Trees::Node, name : String) : Bool
      !@kind.target? || @history.entries(node).none? { |entry| entry.subject == name }
    end

    private def own_entries(node : Trees::Node) : Array(Transforming::HistoryLine)
      entries = @history.entries(node)
      return entries unless @kind.target?

      own = traced_rules.map(&.rule.position).to_set
      entries.select { |entry| entry.rule.nil? || own.includes?(entry.rule.not_nil!.position) }
    end

    private def attached(node : Trees::Node) : Array(Transforming::HistoryLine)
      @history.entries(node).select { |entry| entry.mapped || entry.attached }
    end

    private def map_answer(
      node : Trees::Node,
      name : String,
      entries : Array(Transforming::HistoryLine),
      misses : Bool,
    ) : NameAnswer
      attribute = node.node_type.attribute_named(name)
      unless attribute
        lines = misses ? skipped_for_lacking(node, name) : [] of Line

        return NameAnswer.new(name.naming.kebab, false, misses ? lines.size : nil, lines, declared: false)
      end

      held = node.attachments(attribute.key) || [] of Trees::Attachment
      ranked = entries.each_with_index.to_a
      attaching, keywords = ranked.partition { |entry, _| entry.attached }
      lines = attaching.group_by { |entry, _| entry.attached.not_nil! }.flat_map do |source, group|
        group.reverse.map_with_index do |(entry, at), index|
          {entry.copy_with(standing: index == 0 && held.includes?(source) != entry.action.remove?).as(Line), at}
        end
      end
      lines += keywords.map { |entry, at| {entry.copy_with(standing: at == ranked.size - 1).as(Line), at} }

      newest = lines.sort_by! { |line, at| {-rank(line), at} }.map(&.[0])
      return NameAnswer.new(name.naming.kebab, !held.empty?, nil, newest) unless misses

      rules, missed = misses_of(node, name)

      NameAnswer.new(name.naming.kebab, !held.empty?, rules, merged(newest, missed))
    end

    private def entry_answer(entry : Trees::Attachment, misses : Bool) : NameAnswer
      node = entry.anchor
      attribute_key = entry.attribute.not_nil!
      key = entry.key.not_nil!
      touched = own_entries(node).select do |traced|
        traced.subject.naming.same?(attribute_key)
      end

      lines = history_lines(touched.compact_map { |traced| keyed(traced, key) }, false, false)
      name = "#{attribute_key.naming.kebab} > ##{key.naming.selector_name}"
      has = node[attribute_key]?.try(&.as_h?).try(&.has_key?(key)) || false
      return NameAnswer.new(name, has, nil, lines) unless misses

      rules = traced_rules.select do |traced|
        traced.rule.tries_node_type?(node) && traced.rule.declarations.any? do |syntax|
          syntax.property.naming.same?(attribute_key) && touches?(syntax, key)
        end
      end

      missed = rules.flat_map { |traced| misses(traced, node, attribute_key) }

      NameAnswer.new(name, has, rules.size, merged(lines, missed))
    end

    private def names_key?(rule : Syntax::Rule?, key : String) : Bool
      places = rule.try(&.declarations.compact_map(&.place).select(&.entries)) || return true
      return true if places.empty?

      rule.not_nil!.declarations.any? do |syntax|
        place = syntax.place || next false
        written = syntax.value.key
        place.key.nil? || place.key.try(&.key?(key)) || written.try { |named| named.kind.call? || named.text == key }
      end
    end

    private def touches?(syntax : Syntax::Declaration, key : String) : Bool
      return true unless syntax.value.kind.entry?

      syntax.values.any? { |value| value.args.first.kind.call? || value.args.first.text == key }
    end

    private def keyed(traced : Transforming::HistoryLine, key : String) : Transforming::HistoryLine?
      return nil unless names_key?(traced.rule, key)

      value = traced.value.try { |text| JSON.parse(text) } || return traced
      hash = value.as_h? || return traced
      return traced if hash.empty?

      hash[key]?.try { |held| traced.copy_with(value: held.to_json) }
    end

    def inspect_rule(
      question : Diagnostics::Question, traced : Transforming::HistoryRule, nodes : Array(Trees::Node),
      limit : Int32 = LIMIT,
      misses_on : Array(Trees::Node)? = nil,
    ) : Answer
      answers, stopped = limited(nodes, limit) do |node|
        explained = misses_on.nil? || misses_on.includes?(node)
        names = given(traced.rule).uniq.select { |name| Syntax::Rule.names?(node, name) }
        found = names.map { |name| rule_name(node, name, traced, explained) }.reject(&.lines.empty?)

        {found, explained} unless found.empty?
      end

      stopped ? Answer.new(question, answers, stopped: limit) : Answer.new(question, answers)
    end

    private def shown_lines(line : Line) : Int32
      case line
      in Transforming::HistoryLine then {line.items.size, 1}.max
      in MissLine                  then 1
      end
    end

    private def fitting(lines : Array(Line), left : Int32) : Array(Line)
      lines.take_while do |line|
        left -= shown_lines(line)

        left >= 0
      end
    end

    private def limited(
      nodes : Array(Trees::Node),
      limit : Int32,
      & : Trees::Node -> {Array(NameAnswer), Bool}?
    ) : {Array(NodeAnswer), Bool}
      left = limit
      answers = [] of NodeAnswer
      nodes.each do |node|
        return {answers, true} if left <= 0

        found, misses = yield(node) || next
        kept = [] of NameAnswer
        found.each do |answered|
          size = answered.lines.sum { |line| shown_lines(line) }
          if size > left || left <= 0
            kept << answered.copy_with(lines: fitting(answered.lines, left), rules: nil) if left > 0
            answers << NodeAnswer.new(node, kept, misses)

            return {answers, true}
          end

          left -= size
          kept << answered
        end

        answers << NodeAnswer.new(node, kept, misses)
      end

      {answers, false}
    end

    private def rule_name(
      node : Trees::Node,
      name : String,
      traced : Transforming::HistoryRule,
      explained : Bool,
    ) : NameAnswer
      entries = own_entries(node).select { |entry| entry.subject.naming.same?(name) }
      found = if @kind.map?
                map_answer(node, name, entries.select { |entry| entry.mapped || entry.attached }, false)
              else
                answer(node, name, entries, false)
              end
      found = found.copy_with(lines: [] of Line) unless entries.any? { |entry| entry.rule == traced.rule }
      return found unless explained

      found.copy_with(lines: merged(found.lines, misses(traced, node, name)))
    end

    private def custom(node : Trees::Node, name : String, entries : Array(Transforming::HistoryLine)) : NameAnswer
      return NameAnswer.new(name, true, nil, history_lines(entries, false, false)) unless entries.empty?

      holder = node.owner
      while holder
        if holder.custom.has_key?(name)
          held = @history.entries(holder).select(&.subject.==(name))

          return NameAnswer.new(name, true, nil, history_lines(held, false, false), inherited_from: holder)
        end

        holder = holder.owner
      end

      setting = @custom_attributes[name]? || return NameAnswer.new(name, false, nil, [] of Line)
      value = Syntax::Value.combined(setting.values).to_json
      entry = Transforming::HistoryLine.new(Transforming::Action::Edit, name, nil, nil, [0], value,
        config: setting.position)

      NameAnswer.new(name, true, nil, [entry.copy_with(standing: true).as(Line)], from_config: true)
    end

    private def answer(
      node : Trees::Node,
      name : String,
      entries : Array(Transforming::HistoryLine),
      misses : Bool,
    ) : NameAnswer
      return custom(node, name, entries) if name.naming.custom?

      attribute = node.node_type.attribute_named(name)
      unless attribute
        lines = misses ? skipped_for_lacking(node, name) : [] of Line

        return NameAnswer.new(name, false, misses ? lines.size : nil, lines, declared: false)
      end

      values = !attribute.collection.single? && !attribute.holds_nodes?
      if entries.empty? && loaded?(node) && untouched?(node, name)
        entries = [Transforming::History.init(node, name, node.attribute_value(name))].compact
      end
      lines = if attribute.collection.hash?
                hash_lines(entries)
              else
                history_lines(entries, !attribute.collection.single?, values)
              end
      union_kind = attribute.union.try(&.kind)
      unless misses
        rules = 0 if lines.empty? && (!untouched?(node, name) || unattached?(node, attribute))

        return NameAnswer.new(name, has?(node, name), rules, lines, union_kind: union_kind)
      end

      rules, missed = misses_of(node, name)
      lines = merged(lines, missed)
      unattached = lines.empty? && unattached?(node, attribute)

      NameAnswer.new(name, has?(node, name), rules, lines, unattached: unattached, union_kind: union_kind)
    end

    private def merged(lines : Array(Line), missed : Array(Line)) : Array(Line)
      (lines + missed).each_with_index.to_a.sort_by! { |line, index| {-rank(line), index} }.map(&.[0])
    end

    private def history_lines(entries : Array(Transforming::HistoryLine), list : Bool, values : Bool) : Array(Line)
      newest = entries.reverse
      first = newest.index { |entry| !entry.kept } || 0
      last = list ? newest.index { |entry| !entry.kept && last_write?(entry, values) } || newest.size - 1 : first
      built = values ? built_end(newest, first) : -1

      lines = newest.map_with_index do |entry, index|
        standing = ((index <= last || index <= built) && !entry.kept) || configured?(newest, first, index)
        entry.copy_with(standing: standing).as(Line)
      end

      lines.chunk_while { |later, earlier| same_rule?(later, earlier) }.flat_map(&.reverse).to_a
    end

    private def configured?(newest : Array(Transforming::HistoryLine), first : Int32, index : Int32) : Bool
      winner = newest[first]? || return false

      index == first + 1 && newest[index].slot && winner.action.edit? && winner.rule == newest[index].rule
    end

    private def built_end(newest : Array(Transforming::HistoryLine), first : Int32) : Int32
      winner = newest[first]? || return -1
      return -1 unless winner.action.edit?

      at = first
      while (entry = newest[at + 1]?) && entry.rule == winner.rule && entry.action.add? && entry.order != winner.order
        at += 1
      end

      at
    end

    private def hash_lines(entries : Array(Transforming::HistoryLine)) : Array(Line)
      newest = entries.reverse
      cleared = newest.index { |entry| written?(entry) && (entry.action.remove? || EMPTIED.includes?(entry.value)) }
      last = cleared || newest.size - 1

      lines = newest.map_with_index do |entry, index|
        entry.copy_with(standing: index <= last && written?(entry)).as(Line)
      end

      lines.chunk_while { |later, earlier| same_rule?(later, earlier) }.flat_map(&.reverse).to_a
    end

    private def written?(entry : Transforming::HistoryLine) : Bool
      !entry.kept && !entry.unchanged
    end

    private def same_rule?(later : Line, earlier : Line) : Bool
      first = later.as?(Transforming::HistoryLine).try(&.rule) || return false
      second = earlier.as?(Transforming::HistoryLine).try(&.rule) || return false

      first.position == second.position && later.order == earlier.order && later.rank == earlier.rank
    end

    private def last_write?(entry : Transforming::HistoryLine, values : Bool) : Bool
      EMPTIED.includes?(entry.value) || (values && entry.action.edit? && !entry.reorders?)
    end

    private def traced_rules : Array(Transforming::HistoryRule)
      @history.rules.select(&.kind.==(@kind))
    end

    private def rank(line : Line) : Int32
      case line
      in Transforming::HistoryLine then line.rank
      in MissLine                  then line.rank
      end
    end

    private def asked?(name : String, asked : String?) : Bool
      asked.nil? || name.naming.same?(asked)
    end

    private def missed_names(node : Trees::Node, asked : String?) : Array(String)
      given = traced_rules.flat_map { |traced| given(traced.rule) }
      candidates = given.select { |name| asked?(name, asked) }.uniq

      candidates.reject do |name|
        node.node_type.attribute_key(name) ? misses_of(node, name)[1].empty? : skipped_for_lacking(node, name).empty?
      end
    end

    private def given(rule : Syntax::Rule) : Array(String)
      rule.declarations.map(&.property)
    end

    private def misses_of(node : Trees::Node, name : String) : {Int32, Array(Line)}
      rules = traced_rules.select do |traced|
        given(traced.rule).any? { |own| own.naming.same?(name) } && traced.rule.tries_node_type?(node)
      end

      {rules.size, rules.flat_map { |traced| misses(traced, node, name) }}
    end

    private def skipped_for_lacking(node : Trees::Node, name : String) : Array(Line)
      holding = @tree.schema.node_types.values.select(&.attribute_key(name))
      return [] of Line if holding.empty?

      holders = holding.map(&.keyword)
      attribute = holding.first.attribute_named(name)

      traced_rules.compact_map do |traced|
        rule = traced.rule
        next unless given(rule).any? { |own| own.naming.same?(name) }
        next unless rule.tries_node_type?(node) && rule.matches?(node)

        index = rule.selectors.index!(&.matches?(node))
        miss = elsewhere(name, holders, node)
        missed(traced, name, attribute, index, miss).as(Line)
      end
    end

    private def elsewhere(name : String, holders : Array(String), node : Trees::Node) : Selectors::Miss
      miss = Selectors::Miss.new.value(name).text(" is on ")
      holders.each_with_index do |holder, at|
        miss.text(at == holders.size - 1 ? " and " : ", ") if at > 0
        miss.value(holder)
      end

      miss.text(", not ").value(node.node_type.keyword)
    end

    @config : Hash(String, Trees::Value)? = nil

    private def config : Hash(String, Trees::Value)
      @config ||= @custom_attributes.transform_values { |setting| Syntax::Value.combined(setting.values) }
    end

    private def misses(traced : Transforming::HistoryRule, node : Trees::Node, name : String) : Array(Line)
      rank = @history.rank(traced.rule, name)
      found = @judged.misses(traced.rule, node) ||
              traced.rule.misses(node, Functions::Context.judging(node, config, (rank if rank >= 0)))

      attribute = node.node_type.attribute_named(name)

      found.map { |index, failure| missed(traced, name, attribute, index, failure).as(Line) }
    end

    private def missed(
      traced : Transforming::HistoryRule,
      name : String,
      attribute : Attributes::Attribute?,
      index : Int32,
      miss : Selectors::Miss,
    ) : MissLine
      rule = traced.rule
      declaration = rule.declarations.find(&.property.naming.same?(name)).not_nil!
      action = attribute.try { |on| MeantAction.new(@tree.schema, on, declaration.value, @kind.map?).action }
      action ||= Transforming::Action::Edit

      MissLine.new(rule, traced.order, [index], miss, @history.rank(rule, name), action, declaration.position)
    end

    private def has?(node : Trees::Node, name : String) : Bool
      mark = node.node_type.attribute_named(name).try(&.marks?)
      return Selectors::AttributeSelector.truthy?(node, name) if mark

      node.has_attribute?(name)
    end
  end
end
