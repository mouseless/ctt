module Ctt::Output
  class AnswerText
    LAYOUT_INDENT  = "  "
    LAYOUT_GAP     = " "
    LAYOUT_LIST    = ", "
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
    NOTE_NO_MAP_HITS  = "(no rules hit)" # TODO NOTE_NO_HITS__MAP
    NOTE_UNTRIED      = "(no rules hit or missed)"
    NOTE_UNCHANGED    = "nothing changed"
    NOTE_OTHER_CAUSES = "other causes may apply"
    NOTE_INHERITED    = "inherited from "
    CONFIG            = "@config"

    def initialize(
      @paint : Paint = Paint.plain,
    )
    end

    def render(answer : Answer) : String
      return nothing(answer) if answer.nodes.empty?

      lines = [] of String
      answer.nodes.each do |found|
        next map_lines(found, lines) if answer.question.rule_kind == Transforming::Result::RULE_KIND_MAP

        lines << node_heading(found.node)
        lines << LAYOUT_INDENT + @paint.gray(found.explained ? NOTE_UNTRIED : NOTE_NO_HITS) if found.names.empty?
        found.names.each { |name| name_lines(found.node, name, lines) }
      end

      answer.stopped.try do |limit|
        stopped = "(stopped at #{limit} #{limit == 1 ? "line" : "lines"}; narrow the selector or raise --limit)"
        lines << @paint.gray(stopped)
      end

      lines.join("\n")
    end

    private def nothing(answer : Answer) : String
      note = answer.unreached.try { |why| unreached(why) } || @paint.gray(NOTE_NOTHING)
      text = "#{heading(answer.question.selector)}\n#{LAYOUT_INDENT}#{note}"
      answer.hint.try do |step|
        hint = @paint.style(Diagnostics::Diagnostic::HINT, :cyan)

        return "#{text}\n#{LAYOUT_INDENT}#{hint} #{NextStepText.new(step)}"
      end

      text
    end

    private def heading(label : String) : String
      @paint.style(label, :light_blue)
    end

    private def node_heading(
      node : Trees::Node,
      after : String = "",
    ) : String
      return heading(node.node_type.keyword + after) if node.root?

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

      runs << {after, false} unless after.empty?

      @paint.runs(runs) { |text, generated| generated ? @paint.gray(text) : heading(text) }
    end

    private def map_lines(found : NodeAnswer, lines : Array(String)) : Nil
      node = found.node
      if found.names.empty?
        lines << map_heading(node)
        attached_line(node).try { |line| lines << line }

        return lines << LAYOUT_INDENT + @paint.gray(NOTE_NO_MAP_HITS)
      end

      found.names.each do |name|
        lines << map_heading(node, "::#{name.name.naming.kebab}")
        attached_line(node).try { |line| lines << line }
        (name.attachments || [] of AttachmentAnswer).each do |attachment|
          sign, color = MARK_HAS[attachment.attached]
          lines << "#{@paint.style(sign, color)}#{LAYOUT_GAP}#{@paint.style(source_label(attachment.source), :magenta)}"
          attachment.lines.each do |line|
            next unless line.is_a?(Transforming::HistoryLine)

            lines << (line.standing ? LAYOUT_INDENT * 2 + winner(line) : overridden(line))
          end
        end

        lines << lacking(node, name) unless name.declared
      end
    end

    private def map_heading(
      node : Trees::Node,
      after : String = "",
    ) : String
      return node_heading(node, after) if node.root? && after.empty?
      return node_heading(node, after) unless node.attached_source

      heading(target_path(node) + after)
    end

    private def attached_line(node : Trees::Node) : String?
      source = node.attached_source || return nil

      LAYOUT_GAP + @paint.gray(@paint.attached) + LAYOUT_GAP +
        @paint.style(source_label(source), :dark_gray, italic: true)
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
      source = link.attached_source || return own
      id = source.id
      return "#{own}##{id.text.naming.selector_name}" unless id.generated?

      last ? "#{own}##{source.shown_id}" : own
    end

    private def name_lines(node : Trees::Node, name : NameAnswer, lines : Array(String)) : Nil
      sign, color = MARK_HAS[name.has]
      lines << "#{@paint.style(sign, color)}#{LAYOUT_GAP}#{@paint.style(name.name, :magenta)}"
      inherited(name).try { |from| lines << LAYOUT_INDENT * 2 + note({NOTE_INHERITED, false}, {from, true}) }
      previous = nil.as(Position?)
      name.lines.each do |line|
        lines << case line
        in Transforming::HistoryLine then line.standing ? LAYOUT_INDENT * 2 + winner(line) : overridden(line)
        in MissLine                  then LAYOUT_INDENT * 2 + miss_line(line, line.rule.position == previous)
        end

        previous = line.as?(MissLine).try(&.rule.position)
      end

      if !name.declared && name.lines.empty?
        lines << lacking(node, name)
      elsif name.rules == 0
        lines << LAYOUT_INDENT * 2 + note({"(no rule gives '", false}, {name.name, true}, {"')", false})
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

      name.inherited_from.try { |node| [node.node_type.keyword, node.shown_ref_id].reject(&.empty?).join(' ') }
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

      parts = [order(miss.order), @paint.gray(MARK_MISSED), paths(rule, miss.paths), @paint.arrow, location(rule)]
      line = parts.join(LAYOUT_GAP)

      [line, reason(rule), warning(expectation(miss.miss))].compact.join('\n')
    end

    private def location(rule : Syntax::Rule) : String
      @paint.link(@paint.gray(rule.position.to_s), rule.position)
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
      @paint.runs(failure.segments) { |text, value| @paint.style(text, :dark_gray, bold: value, italic: true) }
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

    private def marker(entry : Transforming::HistoryLine) : String
      symbol, color = MARK_CHANGES[entry.action]? || {MARK_EDIT, Colorize::ColorANSI::Yellow}
      value = shown(entry, symbol).try { |text| @paint.style(text, :green) }

      [@paint.style(symbol, color), value].compact.join(LAYOUT_GAP)
    end

    private def shown(entry : Transforming::HistoryLine, symbol : String) : String?
      entry.written || (entry.value if symbol == MARK_EDIT)
    end

    private def winner(entry : Transforming::HistoryLine) : String
      parts = [order(entry.order || MARK_INIT), marker(entry)]
      entry.config.try do |at|
        return (parts + [CONFIG, @paint.arrow, @paint.link(@paint.gray(at.to_s), at)]).join(LAYOUT_GAP)
      end
      rule = entry.rule || return parts.join(LAYOUT_GAP)

      parts << paths(rule, entry.paths) << @paint.arrow << location(rule)

      [parts.join(LAYOUT_GAP), reason(rule), unchanged(entry)].compact.join('\n')
    end

    private def overridden(entry : Transforming::HistoryLine) : String
      rule = entry.rule
      mark = MARK_CHANGES[entry.action]?.try(&.[0]) || MARK_EDIT
      symbol = [mark, shown(entry, mark)].compact.join(LAYOUT_GAP)
      return @paint.struck(LAYOUT_INDENT * 2, [{MARK_INIT + LAYOUT_GAP + symbol, nil}]) unless rule

      arrow = LAYOUT_GAP + @paint.arrow + LAYOUT_GAP
      selectors = @paint.enabled? || entry.paths.empty? ? rule.text : active_text(rule, entry.paths)

      segments = [
        {"#{entry.order}#{LAYOUT_GAP}#{symbol}#{LAYOUT_GAP}#{selectors}#{arrow}", nil},
        {rule.position.to_s, rule.position},
      ] of {String, Position?}

      [@paint.struck(LAYOUT_INDENT * 2, segments), reason(rule), unchanged(entry)].compact.join('\n')
    end
  end
end
