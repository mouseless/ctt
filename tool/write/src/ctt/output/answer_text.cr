module Ctt::Output
  class AnswerText
    LAYOUT_INDENT  = "  "
    LAYOUT_GAP     = " "
    LAYOUT_LIST    = ", "
    LAYOUT_VALUE   = " -"
    LAYOUT_CUT     = "..."
    LAYOUT_JSON    = 60
    LAYOUT_MESSAGE = LAYOUT_INDENT * 2 + " " * (MARK_INIT.size + LAYOUT_GAP.size * 2 + MARK_MISSED.size)

    MARK_INIT    = "··INIT··"
    MARK_EDIT    = "~~~"
    MARK_MISSED  = "..."
    MARK_INFO    = "i"
    MARK_WARNING = "!"
    MARK_HAS     = {true => {"+", Colorize::ColorANSI::Green}, false => {"-", Colorize::ColorANSI::Red}}
    MARK_CHANGES = {
      Transforming::Action::Add    => {"+++", Colorize::ColorANSI::Green},
      Transforming::Action::Remove => {"---", Colorize::ColorANSI::Red},
    }

    PATH_WIDTH = 80
    PATH_STEP  = " > "
    PATH_CUT   = "..."

    NOTE_NOTHING      = "(nothing matches)"
    NOTE_NO_HITS      = "(no rules hit; --misses shows why)"
    NOTE_UNTRIED      = "(no rules hit or missed)"
    NOTE_UNATTACHED   = "(nothing attached to build on)"
    NOTE_UNCHANGED    = "nothing changed"
    NOTE_OTHER_CAUSES = "other causes may apply"
    NOTE_INHERITED    = "inherited from "
    NOTE_TOUCHER      = "no rule"
    NOTE_TOUCHERS     = {Transforming::Result::RULE_KIND_TARGET => "no target rule"}
    CONFIG            = "@config"

    def initialize(
      @paint : Paint = Paint.plain,
    )
    end

    def render(answer : Answer) : String
      return nothing(answer) if answer.nodes.empty?

      lines = [] of String
      answer.nodes.each do |found|
        kind = answer.question.rule_kind
        next map_lines(found, lines, kind) unless kind == Transforming::Result::RULE_KIND_SOURCE

        lines << node_heading(found.node)
        lines << LAYOUT_INDENT + @paint.gray(found.explained ? NOTE_UNTRIED : NOTE_NO_HITS) if found.names.empty?
        found.names.each { |name| name_lines(found.node, name, lines, kind) }
      end

      answer.stopped.try do |limit|
        stopped = "(stopped at #{"line".wording.counted(limit)}; narrow the selector or raise --limit)"
        lines << @paint.gray(stopped)
      end

      answer.hint.try do |next_step|
        lines << "#{LAYOUT_INDENT}#{@paint.style(Diagnostics::Diagnostic::HINT, :cyan)} #{NextStepText.new(next_step)}"
      end

      lines.join("\n")
    end

    private def nothing(answer : Answer) : String
      note = answer.unreached.try { |why| unreached(why) } || @paint.gray(NOTE_NOTHING)
      text = "#{heading(answer.question.selector)}\n#{LAYOUT_INDENT}#{note}"
      answer.hint.try do |next_step|
        hint = @paint.style(Diagnostics::Diagnostic::HINT, :cyan)

        return "#{text}\n#{LAYOUT_INDENT}#{hint} #{NextStepText.new(next_step)}"
      end

      text
    end

    private def heading(label : String) : String
      @paint.style(label, :light_blue)
    end

    private def node_heading(node : Trees::Node) : String
      return heading(node.node_type.keyword) if node.root?

      chain = [node]
      while (owner = chain.first.owner) && !owner.root?
        chain.unshift(owner)
      end

      runs = [{"#{node.node_type.keyword} ", false}]
      chain.each_with_index do |link, index|
        generated = link.id.generated?
        runs << {Trees::Id::SEPARATOR.to_s, generated} if index > 0
        runs << {link.shown_id, generated}
      end

      @paint.runs(runs) { |text, generated| generated ? @paint.gray(text) : heading(text) }
    end

    private def map_lines(found : NodeAnswer, lines : Array(String), kind : String) : Nil
      node = found.node
      lines << map_heading(node)
      attached_line(node).try { |line| lines << line }
      return lines << LAYOUT_INDENT + @paint.gray(found.explained ? NOTE_UNTRIED : NOTE_NO_HITS) if found.names.empty?

      found.names.each { |name| name_lines(node, name, lines, kind) }
    end

    private def map_heading(node : Trees::Node) : String
      return node_heading(node) if node.root? || !node.attachment

      heading(target_path(node))
    end

    private def attached_line(node : Trees::Node) : String?
      attachment = node.attachment || return nil
      text = Transforming::HistoryLine.attachment_text(attachment) if attachment.key || attachment.value
      label = text || source_label(attachment.anchor)

      LAYOUT_GAP + @paint.gray(@paint.attached) + LAYOUT_GAP +
        @paint.style(label, :dark_gray, italic: true)
    end

    private def source_label(source : Trees::Node) : String
      source.root? ? source.node_type.keyword : source.label
    end

    private def target_path(node : Trees::Node) : String
      return "" if node.root?

      chain = [node]
      while (owner = chain.first.owner) && !owner.root?
        chain.unshift(owner)
      end

      steps = chain.map_with_index do |link, index|
        {link.attribute.to_s.naming.kebab, compound(link, index == chain.size - 1)}
      end

      whole = steps.join { |attribute, own| "::#{attribute}#{PATH_STEP}#{own}" }
      return whole if whole.size <= PATH_WIDTH || steps.size <= 2

      first_attribute, first = steps.first
      last_attribute, last = steps.last
      named = first.index('#').try { |at| first[at..] } || first

      ["::#{first_attribute}", named, PATH_CUT, "::#{last_attribute}", last].join(PATH_STEP)
    end

    private def compound(link : Trees::Node, last : Bool) : String
      own = link.node_type.keyword
      attachment = link.attachment || return own
      if attachment.value
        return attachment.key.try { |key| "#{own}##{key.naming.selector_name}" } || own
      end

      source = attachment.anchor
      return own if source.root?

      id = source.id
      return "#{own}##{id.text.naming.selector_name}" unless id.generated?

      last ? "#{own}##{source.shown_id}" : own
    end

    private def name_lines(node : Trees::Node, name : NameAnswer, lines : Array(String), kind : String) : Nil
      sign, color = MARK_HAS[name.has]
      lines << "#{@paint.style(sign, color)}#{LAYOUT_GAP}#{@paint.style(name.name, :magenta)}"
      inherited(name).try { |from| lines << LAYOUT_INDENT * 2 + note({NOTE_INHERITED, false}, {from, true}) }
      previous = nil.as(Position?)
      earlier = nil.as(Transforming::HistoryLine?)
      name.lines.each do |line|
        lines << case line
        in Transforming::HistoryLine then history_text(line, same_rule?(earlier, line), built?(earlier, line))
        in MissLine                  then LAYOUT_INDENT * 2 + miss_line(line, line.rule.position == previous)
        end

        previous = line.as?(MissLine).try(&.rule.position)
        earlier = line.as?(Transforming::HistoryLine)
      end

      if !name.declared && name.lines.empty?
        lines << lacking(node, name)
      elsif name.unattached
        lines << LAYOUT_INDENT * 2 + @paint.gray(NOTE_UNATTACHED)
      elsif name.rules == 0
        toucher = NOTE_TOUCHERS[kind]? || NOTE_TOUCHER
        lines << LAYOUT_INDENT * 2 + note({"(#{toucher} touches '", false}, {name.name, true}, {"')", false})
      elsif name.rules.nil? && name.lines.empty?
        lines << LAYOUT_INDENT * 2 + @paint.gray(NOTE_NO_HITS)
      end
    end

    private def lacking(node : Trees::Node, name : NameAnswer) : String
      LAYOUT_INDENT * 2 + note(
        {"(", false}, {node.node_type.keyword, true}, {" has no '", false}, {name.name, true}, {"')", false},
      )
    end

    private def inherited(name : NameAnswer) : String?
      return CONFIG if name.from_config

      name.inherited_from.try { |node| holder_label(node) }
    end

    private def holder_label(node : Trees::Node) : String
      return compound(node, true) if node.attachment && !node.root?

      [node.node_type.keyword, node.shown_ref_id].reject(&.empty?).join(' ')
    end

    private def unreached(why : Unreached) : String
      if node_type = why.node_type
        return note(
          {"(reaches no node: the tree has no ", false}, {node_type, true}, {"; #{NOTE_OTHER_CAUSES})", false},
        )
      end

      note(
        {"(reaches no node: no node in the tree has '", false},
        {why.attribute.to_s, true},
        {"'; #{NOTE_OTHER_CAUSES})", false},
      )
    end

    private def note(*pieces : {String, Bool}) : String
      @paint.runs(pieces.to_a) { |text, name| @paint.style(text, :dark_gray, bold: name) }
    end

    private def miss_line(miss : MissLine, again : Bool) : String
      rule = miss.rule

      if again
        line = [" " * MARK_INIT.size, @paint.gray(MARK_MISSED), paths(rule, miss.paths)].join(LAYOUT_GAP)

        return [line, warning(expectation(miss.miss))].join('\n')
      end

      parts = [order(miss.order), @paint.gray(MARK_MISSED), paths(rule, miss.paths)]
      line = (parts << @paint.arrow << location(rule, miss.declared)).join(LAYOUT_GAP)

      [line, reason(rule), warning(expectation(miss.miss))].compact.join('\n')
    end

    private def location(rule : Syntax::Rule, declared : Position?) : String
      @paint.link(@paint.gray(rule.position.to_s), declared || rule.position)
    end

    private def reason(rule : Syntax::Rule) : String?
      rule.reason.try do |text|
        mark = @paint.style(MARK_INFO, :cyan, bold: true)
        LAYOUT_MESSAGE + mark + LAYOUT_GAP + @paint.style(text, :dark_gray, italic: true)
      end
    end

    private def warning(text : String) : String
      LAYOUT_MESSAGE + @paint.style(MARK_WARNING, :yellow, bold: true) + LAYOUT_GAP + text
    end

    private def unchanged(entry : Transforming::HistoryLine) : String?
      warning(@paint.style(NOTE_UNCHANGED, :dark_gray, italic: true)) if entry.unchanged
    end

    private def order(text : String) : String
      @paint.style(text, :dark_gray, bold: true)
    end

    private def expectation(failure : Selectors::Miss) : String
      @paint.runs(failure.segments) do |text, value|
        @paint.style(value ? cut(text) : text, :dark_gray, bold: value, italic: true)
      end
    end

    private def paths(rule : Syntax::Rule, active : Array(Int32)) : String
      return active_text(rule, active) unless @paint.enabled? || active.empty?

      pieces = [] of {String, Bool}
      rule.selectors.each_with_index do |selector, index|
        pieces << {LAYOUT_LIST, !(active.includes?(index - 1) && active.includes?(index))} if index > 0
        pieces << {selector.text, !active.includes?(index)}
      end

      @paint.runs(pieces) { |text, inactive| inactive ? @paint.gray(text) : text }
    end

    private def active_text(rule : Syntax::Rule, active : Array(Int32)) : String
      active.map { |index| rule.selectors[index].text }.join(LAYOUT_LIST)
    end

    private def same_rule?(before : Transforming::HistoryLine?, entry : Transforming::HistoryLine) : Bool
      rule = entry.rule || return false
      earlier = before.try(&.rule) || return false

      earlier.position == rule.position && before.try(&.order) == entry.order && before.try(&.rank) == entry.rank
    end

    private def built?(configure : Transforming::HistoryLine?, entry : Transforming::HistoryLine) : Bool
      entry.slot && entry.standing && !entry.rule.nil? && configure.try(&.rule) == entry.rule
    end

    private def history_text(entry : Transforming::HistoryLine, again : Bool, built : Bool) : String
      items = entry.items.map { |item| cut(item) }
      return items.join('\n') { |item| repeated(entry, item) } if again && !items.empty?
      return LAYOUT_INDENT * 2 + [order(entry.order.to_s), marker(entry, items.first?, false)].join(LAYOUT_GAP) if built

      first = entry.standing ? LAYOUT_INDENT * 2 + winner(entry, items.first?) : overridden(entry, items.first?)

      ([first] + items.skip(1).map { |item| repeated(entry, item) }).join('\n')
    end

    private def repeated(entry : Transforming::HistoryLine, item : String) : String
      symbol, color = mark_of(entry)
      blank = " " * (MARK_INIT.size + LAYOUT_GAP.size)
      if entry.standing
        return LAYOUT_INDENT * 2 + blank + @paint.style(symbol, color) + LAYOUT_GAP + shown_value(item)
      end

      text = symbol + LAYOUT_GAP + item
      return @paint.struck(LAYOUT_INDENT * 2 + blank, [{text, nil}]) if @paint.enabled?

      @paint.struck(LAYOUT_INDENT * 2, [{blank + text, nil}])
    end

    private def mark_of(entry : Transforming::HistoryLine) : {String, Colorize::ColorANSI}
      MARK_CHANGES[entry.action]? || {MARK_EDIT, Colorize::ColorANSI::Yellow}
    end

    private def marker(entry : Transforming::HistoryLine, item : String?, before_selector : Bool) : String
      symbol, color = mark_of(entry)
      value = item.try { |text| (entry.slot ? @paint.gray(text) : shown_value(text)) + value_end(before_selector) }

      [@paint.style(symbol, color), value].compact.join(LAYOUT_GAP)
    end

    private def cut(text : String) : String
      return text unless text.starts_with?("#{Syntax::Value::WORD_JSON}(") && text.size > LAYOUT_JSON

      text[0, LAYOUT_JSON] + LAYOUT_CUT
    end

    private def shown_value(text : String) : String
      @paint.style(text, :yellow)
    end

    private def value_end(before_selector : Bool) : String
      before_selector && !@paint.enabled? ? LAYOUT_VALUE : ""
    end

    private def winner(entry : Transforming::HistoryLine, item : String?) : String
      parts = [order(entry.order || MARK_INIT), marker(entry, item, !entry.config.nil? || !entry.rule.nil?)]
      entry.config.try do |at|
        return (parts + [CONFIG, @paint.arrow, @paint.link(@paint.gray(at.to_s), at)]).join(LAYOUT_GAP)
      end
      rule = entry.rule || return parts.join(LAYOUT_GAP)

      parts << paths(rule, entry.paths) << @paint.arrow << location(rule, entry.declared)

      [parts.join(LAYOUT_GAP), reason(rule), unchanged(entry)].compact.join('\n')
    end

    private def overridden(entry : Transforming::HistoryLine, value : String?) : String
      rule = entry.rule
      mark = mark_of(entry)[0]
      unless rule
        return @paint.struck(LAYOUT_INDENT * 2, [{[MARK_INIT, mark, value].compact.join(LAYOUT_GAP), nil}])
      end

      symbol = [mark, value.try { |text| text + value_end(true) }].compact.join(LAYOUT_GAP)

      arrow = LAYOUT_GAP + @paint.arrow + LAYOUT_GAP
      selectors = @paint.enabled? || entry.paths.empty? ? rule.text : active_text(rule, entry.paths)

      segments = [
        {"#{entry.order}#{LAYOUT_GAP}#{symbol}#{LAYOUT_GAP}#{selectors}#{arrow}", nil},
        {rule.position.to_s, entry.declared || rule.position},
      ] of {String, Position?}

      [@paint.struck(LAYOUT_INDENT * 2, segments), reason(rule), unchanged(entry)].compact.join('\n')
    end
  end
end
