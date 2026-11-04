module Bake::Output
  # Lays an answer out as text, styled or plain: each member's heading, its
  # names with `+` or `-`, and their lines.
  class AnswerText
    INDENT = "  "
    GAP    = " "
    # What stands in the order's column for what the model already had: the
    # initial value, as wide as an order.
    INIT    = "##INIT##"
    NO_HITS = "(no rules hit)"
    NOTHING = "(nothing matches)"
    LIST    = ", "
    SET     = "~~~"
    MISSED  = "xxx"
    HAS     = {true => {"+", Colorize::ColorANSI::Green}, false => {"-", Colorize::ColorANSI::Red}}
    VERBS   = {Explainer::ADDED => {"+++", Colorize::ColorANSI::Green}, Explainer::REMOVED => {"---", Colorize::ColorANSI::Red}}

    def initialize(@paint : Paint = Paint.plain)
    end

    def render(answer : Answer) : String
      return nothing(answer) if answer.members.empty?

      lines = [] of String
      answer.members.each do |member|
        lines << heading(member.member.label)
        lines << INDENT + @paint.gray(NO_HITS) if member.names.empty?
        member.names.each { |name| name_lines(name, lines) }
      end
      answer.stopped.try { |limit| lines << @paint.gray("(stopped at #{limit} #{limit == 1 ? "line" : "lines"}; narrow the selector or raise --limit)") }

      lines.join("\n")
    end

    # The selector's heading over "(nothing matches)", like any member's, with
    # a next step when there is one.
    private def nothing(answer : Answer) : String
      text = "#{heading(answer.question.selector)}\n#{INDENT}#{@paint.gray(NOTHING)}"
      answer.hint.try { |step| return "#{text}\n#{@paint.style(Diagnostics::Diagnostic::HINT, :cyan)} #{NextStepText.render(step)}" }

      text
    end

    private def heading(label : String) : String
      @paint.style(label, bold: true)
    end

    # The name after its sign, then its lines: the winner first, what it
    # overrode struck below it, misses where their rules ran. Asked for
    # misses, a name without any ends with a note.
    private def name_lines(name : NameAnswer, lines : Array(String)) : Nil
      sign, color = HAS[name.has]
      lines << "#{@paint.style(sign, color)}#{GAP}#{@paint.style(name.name, :magenta)}"
      name.lines.each do |line|
        lines << case line
        in HistoryLine then line.standing ? INDENT * 2 + winner(line.entry) : overridden(line.entry)
        in MissLine    then INDENT * 2 + miss_line(line)
        end
      end

      if rules = name.rules
        lines << INDENT * 2 + @paint.gray(note(name, rules)) if name.lines.none?(MissLine)
      elsif name.lines.empty?
        lines << INDENT * 2 + @paint.gray(NO_HITS)
      end
    end

    private def note(name : NameAnswer, rules : Int32) : String
      if name.valued
        rules.zero? ? "(no rule sets #{name.name})" : "(every rule setting #{name.name} hits)"
      else
        rules.zero? ? "(no rule adds #{name.name})" : "(every rule adding #{name.name} hits)"
      end
    end

    private def miss_line(miss : MissLine) : String
      rule = miss.rule

      [order(miss.order), @paint.gray(MISSED), paths(rule, miss.paths), @paint.arrow, expectation(miss.miss), @paint.arrow,
       @paint.link(@paint.gray(rule.position.to_s), rule.position)].join(GAP)
    end

    private def order(text : String) : String
      @paint.style(text, :dark_gray, bold: true)
    end

    # The expectation in cyan italics, its values bold.
    private def expectation(failure : Filters::Miss) : String
      failure.segments.chunk_while { |a, b| a[1] == b[1] }.join do |run|
        @paint.style(run.join(&.[0]), :cyan, bold: run.first[1], italic: true)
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

    # `+++`, `---`, or `~~~` and the value it set. The model's annotation
    # reads as added.
    private def marker(entry : Baking::TraceEntry) : String
      symbol, color = VERBS[verb(entry)]? || {SET, Colorize::ColorANSI::Yellow}
      value = entry.value.try { |text| @paint.style(text, :green) } if symbol == SET

      [@paint.style(symbol, color), value].compact.join(GAP)
    end

    private def verb(entry : Baking::TraceEntry) : String
      entry.verb == Baking::Trace::FROM_MODEL && entry.value.nil? ? Explainer::ADDED : entry.verb
    end

    private def winner(entry : Baking::TraceEntry) : String
      parts = [order(entry.order || INIT), marker(entry)]
      rule = entry.rule || return parts.join(GAP)

      parts << paths(rule, entry.paths)
      rule.reason.try { |reason| parts << @paint.arrow << @paint.aside(reason) }
      parts << @paint.arrow << @paint.link(@paint.gray(rule.position.to_s), rule.position)

      parts.join(GAP)
    end

    private def overridden(entry : Baking::TraceEntry) : String
      rule = entry.rule
      symbol = VERBS[verb(entry)]?.try(&.[0]) || [SET, entry.value].compact.join(GAP)
      return @paint.struck(INDENT * 2, [{INIT + GAP + symbol, nil}]) unless rule

      arrow = GAP + @paint.arrow + GAP
      reason = rule.reason.try { |text| arrow + (@paint.enabled? ? text : %("#{text}")) }

      selectors = @paint.enabled? || entry.paths.empty? ? rule.text : entry.paths.map { |index| rule.selectors[index].text }.join(LIST)

      @paint.struck(INDENT * 2, [
        {"#{entry.order}#{GAP}#{symbol}#{GAP}#{selectors}#{reason}#{arrow}", nil},
        {rule.position.to_s, rule.position},
      ] of {String, Position?})
    end
  end
end
