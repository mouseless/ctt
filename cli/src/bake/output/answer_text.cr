module Bake::Output
  # Lays an answer out as text, styled or plain, the way --why and --why-not
  # print it.
  class AnswerText
    INDENT    = "  "
    GAP       = " "
    NO_ORDER  = " " * 8
    NO_HITS   = "(no rules hit)"
    NOTHING   = "(nothing matches)"
    EVERY_HIT = "(every rule hits)"
    HEADINGS  = {Explainer::WHY => {"why", Colorize::ColorANSI::Green}, Explainer::WHY_NOT => {"why not", Colorize::ColorANSI::Red}}
    LIST      = ", "
    VERBS     = {"added" => {"+++", Colorize::ColorANSI::Green}, Explainer::REMOVED => {"---", Colorize::ColorANSI::Red}}

    def initialize(@paint : Paint = Paint.plain)
    end

    def render(answer : Answer) : String
      return nothing(answer) if answer.members.empty?

      lines = [] of String
      answer.members.each do |member|
        lines << heading(member.member.label, HEADINGS[answer.question])
        answer.question == Explainer::WHY ? values(member, lines) : names(member, answer.name, lines)
      end

      lines.join("\n")
    end

    # The target's heading over "(nothing matches)", like any member's, with a
    # next step when there is one.
    private def nothing(answer : Answer) : String
      text = "#{heading(answer.target, HEADINGS[answer.question])}\n#{INDENT}#{@paint.gray(NOTHING)}"
      answer.hint.try { |step| return "#{text}\n#{@paint.style(Diagnostics::Diagnostic::HINT, :cyan)} #{NextStepText.render(step)}" }

      text
    end

    # The winner first, overridden lines struck below it.
    private def values(member : MemberAnswer, lines : Array(String)) : Nil
      lines << INDENT + @paint.gray(NO_HITS) if member.values.empty?
      member.values.each do |value|
        lines << INDENT + @paint.style(value.name, :magenta)
        lines << INDENT * 2 + @paint.gray(NO_HITS) if value.lines.empty?
        value.lines.each do |line|
          lines << (line.standing ? INDENT * 2 + winner(line.entry) : overridden(line.entry))
        end
      end
    end

    # The misses under each name; asked about one name, a note when there are
    # none.
    private def names(member : MemberAnswer, asked : String?, lines : Array(String)) : Nil
      if !asked && member.names.empty?
        lines << INDENT + @paint.gray(EVERY_HIT)

        return
      end

      member.names.each do |name|
        lines << INDENT + @paint.style(name.name, :magenta)
        if removal = name.removal
          lines << INDENT * 2 + winner(removal)
        elsif name.misses.empty?
          lines << INDENT * 2 + @paint.gray(note(name))
        end
        name.misses.each { |miss| lines << INDENT * 2 + miss_line(miss) }
      end
    end

    private def note(name : NameMisses) : String
      if name.name.includes?('.')
        name.rules.zero? ? "(no rule sets #{name.name})" : "(every rule setting #{name.name} hits)"
      else
        name.rules.zero? ? "(no rule adds #{name.name})" : "(every rule adding #{name.name} hits)"
      end
    end

    # "why -> type Customer", the answer's kind green or red so the two read
    # apart at a glance.
    private def heading(label : String, answer : {String, Colorize::ColorANSI}) : String
      word, color = answer

      [@paint.style(word, color, bold: true), @paint.arrow, @paint.style(label, :yellow, bold: true)].join(GAP)
    end

    private def miss_line(miss : MissLine) : String
      rule = miss.rule

      [@paint.gray(miss.order), paths(rule, miss.paths), @paint.arrow, expectation(miss.miss), @paint.arrow,
       @paint.link(@paint.gray(rule.position.to_s), rule.position)].join(GAP)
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

    private def winner(entry : Baking::TraceEntry) : String
      rule = entry.rule
      return NO_ORDER + GAP + from_model(entry) unless rule

      symbol, color = VERBS[entry.verb]? || {entry.value || entry.verb, Colorize::ColorANSI::Green}
      parts = [@paint.gray(entry.order.to_s), @paint.style(symbol, color), paths(rule, entry.paths)]
      rule.reason.try { |reason| parts << @paint.arrow << @paint.aside(reason) }
      parts << @paint.arrow << @paint.link(@paint.gray(rule.position.to_s), rule.position)

      parts.join(GAP)
    end

    # "from the model", after the value when it is a property's.
    private def from_model(entry : Baking::TraceEntry) : String
      verb = @paint.gray(entry.verb)
      entry.value.try { |value| return "#{@paint.style(value, :green)}#{GAP}#{verb}" }

      verb
    end

    private def overridden(entry : Baking::TraceEntry) : String
      rule = entry.rule
      return @paint.struck(INDENT * 2, [{NO_ORDER + GAP + [entry.value, entry.verb].compact.join(GAP), nil}]) unless rule

      symbol = VERBS[entry.verb]?.try(&.[0]) || entry.value || entry.verb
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
