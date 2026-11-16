module Ctt::Output
  # Lays an answer out as text, styled or plain: each node's heading, its
  # names with `+` or `-`, and their lines.
  class AnswerText
    INDENT = "  "
    GAP    = " "
    # What stands in the order's column for what the tree already had: the
    # initial value, as wide as an order.
    INIT    = "##INIT##"
    NO_HITS = "(no rules hit; --misses shows why)"
    # After a hit that changed nothing: a removal with nothing to remove.
    UNCHANGED = "nothing changed"
    # With misses: a node no rule tries.
    UNTRIED = "(no rules hit or missed)"
    NOTHING = "(nothing matches)"
    LIST    = ", "
    EDIT    = "~~~"
    MISSED  = "..."
    # A line's messages go under it, lined up with its selector, each after
    # its mark: `i` for the rule's reason, `!` for what went wrong. The marks
    # carry the colour, and the text is gray italics, so the rule's line stays
    # the brightest.
    MESSAGE = INDENT * 2 + " " * (INIT.size + GAP.size * 2 + MISSED.size)
    INFO    = "i"
    WARNING = "!"
    HAS     = {true => {"+", Colorize::ColorANSI::Green}, false => {"-", Colorize::ColorANSI::Red}}
    VERBS   = {
      Explainer::ADDED   => {"+++", Colorize::ColorANSI::Green},
      Explainer::REMOVED => {"---", Colorize::ColorANSI::Red},
    }

    def initialize(@paint : Paint = Paint.plain)
    end

    def render(answer : Answer) : String
      return nothing(answer) if answer.nodes.empty?

      lines = [] of String
      answer.nodes.each do |found|
        lines << node_heading(found.node)
        lines << INDENT + @paint.gray(answer.question.misses ? UNTRIED : NO_HITS) if found.names.empty?
        found.names.each { |name| name_lines(found.node, name, lines) }
      end
      answer.stopped.try do |limit|
        stopped = "(stopped at #{limit} #{limit == 1 ? "line" : "lines"}; narrow the selector or raise --limit)"
        lines << @paint.gray(stopped)
      end

      lines.join("\n")
    end

    # The selector's heading over "(nothing matches)", like any node's, with
    # a next step when there is one.
    private def nothing(answer : Answer) : String
      text = "#{heading(answer.question.selector)}\n#{INDENT}#{@paint.gray(NOTHING)}"
      answer.hint.try do |step|
        return "#{text}\n#{@paint.style(Diagnostics::Diagnostic::HINT, :cyan)} #{NextStepText.render(step)}"
      end

      text
    end

    private def heading(label : String) : String
      @paint.style(label, :light_blue)
    end

    # A node's type and ref ID, light blue, each generated ID in it gray with
    # its slash, so a given one stands out.
    private def node_heading(node : Domain::Node) : String
      chain = [node]
      while owner = chain.first.owner
        chain.unshift(owner)
      end
      runs = [{"#{node.node_type.keyword} ", false}]
      chain.each_with_index do |link, index|
        generated = link.id.generated?
        runs << {Domain::Id::SEPARATOR.to_s, generated} if index > 0
        runs << {link.shown_id, generated}
      end

      runs.chunk_while { |one, other| one[1] == other[1] }.join do |run|
        text = run.join(&.[0])
        run.first[1] ? @paint.gray(text) : heading(text)
      end
    end

    # The name after its sign, then its lines: the winner first, what it
    # overrode struck below it, misses where their rules ran. A note only
    # where no line can say why: no rule adds or sets the name, or without
    # misses, nothing hit it.
    private def name_lines(node : Domain::Node, name : NameAnswer, lines : Array(String)) : Nil
      sign, color = HAS[name.has]
      lines << "#{@paint.style(sign, color)}#{GAP}#{@paint.style(name.name, :magenta)}"
      # A rule missing on several of its selectors gives its order, location
      # and reason once, at its first miss.
      previous = nil.as(Position?)
      name.lines.each do |line|
        lines << case line
        in HistoryLine then line.standing ? INDENT * 2 + winner(line.entry) : overridden(line.entry)
        in MissLine    then INDENT * 2 + miss_line(line, line.rule.position == previous)
        end
        previous = line.as?(MissLine).try(&.rule.position)
      end

      if !name.declared
        lines << INDENT * 2 + @paint.gray("(#{node.node_type.keyword} has no #{name.name})")
      elsif name.rules == 0
        lines << INDENT * 2 + @paint.gray("(no rule gives #{name.name})")
      elsif name.rules.nil? && name.lines.empty?
        lines << INDENT * 2 + @paint.gray(NO_HITS)
      end
    end

    private def miss_line(miss : MissLine, again : Bool) : String
      rule = miss.rule

      if again
        line = [" " * INIT.size, @paint.gray(MISSED), paths(rule, miss.paths)].join(GAP)

        return [line, warning(expectation(miss.miss))].join('\n')
      end

      line = [order(miss.order), @paint.gray(MISSED), paths(rule, miss.paths), @paint.arrow, location(rule)].join(GAP)

      [line, reason(rule), warning(expectation(miss.miss))].compact.join('\n')
    end

    private def location(rule : Syntax::Rule) : String
      @paint.link(@paint.gray(rule.position.to_s), rule.position)
    end

    private def reason(rule : Syntax::Rule) : String?
      rule.reason.try do |text|
        MESSAGE + @paint.style(INFO, :cyan, bold: true) + GAP + @paint.style(text, :dark_gray, italic: true)
      end
    end

    private def warning(text : String) : String
      MESSAGE + @paint.style(WARNING, :yellow, bold: true) + GAP + text
    end

    private def unchanged(entry : Transforming::TraceEntry) : String?
      warning(@paint.style(UNCHANGED, :dark_gray, italic: true)) if entry.unchanged
    end

    private def order(text : String) : String
      @paint.style(text, :dark_gray, bold: true)
    end

    # The expectation in gray italics, its values bold.
    private def expectation(failure : Selectors::Miss) : String
      failure.segments.chunk_while { |a, b| a[1] == b[1] }.join do |run|
        @paint.style(run.join(&.[0]), :dark_gray, bold: run.first[1], italic: true)
      end
    end

    # The rule's selectors: the active ones as is, the rest of the list gray,
    # with a comma gray unless it sits between two active ones. Plain text
    # has no gray, so it prints only the active ones.
    private def paths(rule : Syntax::Rule, active : Array(Int32)) : String
      unless @paint.enabled? || active.empty?
        return active.map { |index| rule.selectors[index].text }.join(LIST)
      end

      pieces = [] of {String, Bool}
      rule.selectors.each_with_index do |selector, index|
        pieces << {LIST, !(active.includes?(index - 1) && active.includes?(index))} if index > 0
        pieces << {selector.text, !active.includes?(index)}
      end

      pieces.chunk_while { |a, b| a[1] == b[1] }.join do |run|
        text = run.join(&.[0])
        run.first[1] ? @paint.gray(text) : text
      end
    end

    # `+++`, `---`, or `~~~` and the value it set; a value the sheet writes
    # as a word or a call shows as written: `--- none`, `~~~ empty`.
    private def marker(entry : Transforming::TraceEntry) : String
      symbol, color = VERBS[entry.verb]? || {EDIT, Colorize::ColorANSI::Yellow}
      value = shown(entry, symbol).try { |text| @paint.style(text, :green) }

      [@paint.style(symbol, color), value].compact.join(GAP)
    end

    private def shown(entry : Transforming::TraceEntry, symbol : String) : String?
      entry.written || (entry.value if symbol == EDIT)
    end

    private def winner(entry : Transforming::TraceEntry) : String
      parts = [order(entry.order || INIT), marker(entry)]
      rule = entry.rule || return parts.join(GAP)

      parts << paths(rule, entry.paths) << @paint.arrow << location(rule)

      [parts.join(GAP), reason(rule), unchanged(entry)].compact.join('\n')
    end

    private def overridden(entry : Transforming::TraceEntry) : String
      rule = entry.rule
      verb = VERBS[entry.verb]?.try(&.[0]) || EDIT
      symbol = [verb, shown(entry, verb)].compact.join(GAP)
      return @paint.struck(INDENT * 2, [{INIT + GAP + symbol, nil}]) unless rule

      arrow = GAP + @paint.arrow + GAP
      selectors = if @paint.enabled? || entry.paths.empty?
                    rule.text
                  else
                    entry.paths.map { |index| rule.selectors[index].text }.join(LIST)
                  end

      segments = [
        {"#{entry.order}#{GAP}#{symbol}#{GAP}#{selectors}#{arrow}", nil},
        {rule.position.to_s, rule.position},
      ] of {String, Position?}

      # Only the line is struck: its messages stay readable under it.
      [@paint.struck(INDENT * 2, segments), reason(rule), unchanged(entry)].compact.join('\n')
    end
  end
end
