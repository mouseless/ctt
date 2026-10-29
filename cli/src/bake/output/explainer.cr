module Bake::Output
  class Explainer
    INDENT    = "  "
    GAP       = " "
    NO_ORDER  = " " * 8
    NO_HITS   = "(no rules hit)"
    ANSWERS   = { {"why", Colorize::ColorANSI::Green}, {"why not", Colorize::ColorANSI::Red} }
    EVERY_HIT = "(every rule hits)"
    LIST      = ", "
    VERBS     = {"added" => {"+++", Colorize::ColorANSI::Green}, "removed" => {"---", Colorize::ColorANSI::Red}}

    def initialize(@model : Domain::Model, @trace : Baking::Trace, @paint : Paint = Paint.plain)
    end

    # Each value's history, winner first, overridden ones struck below it.
    def why(selector : Syntax::Selector) : String
      lines = [] of String
      matching(selector).each do |member|
        lines << heading(member, ANSWERS.first)
        history = @trace.entries(member).group_by(&.subject)
        lines << INDENT + @paint.gray(NO_HITS) if history.empty?
        history.each do |subject, entries|
          lines << INDENT + @paint.style(subject, :magenta)
          entries.reverse.each_with_index do |entry, index|
            lines << (index.zero? ? INDENT * 2 + winner(entry) : overridden(entry))
          end
        end
      end

      answer(lines, selector)
    end

    # Why each member didn't get `subject`: the rules that add it and miss, under
    # its name. Without `subject`, every rule's misses, under the annotation
    # each one places.
    def why_not(selector : Syntax::Selector, subject : String? = nil) : String
      lines = [] of String
      matching(selector).each do |member|
        lines << heading(member, ANSWERS.last)
        lines.concat(subject ? asked(member, subject) : every_miss(member))
      end

      answer(lines, selector)
    end

    private def asked(member : Domain::Member, subject : String) : Array(String)
      rules = @trace.rules.select { |traced| places?(traced.rule, subject, only_adds: true) }
      misses = rules.flat_map { |traced| misses(traced, member) }
      misses = [INDENT + @paint.gray(no_misses(subject, rules))] if misses.empty?

      [INDENT + @paint.style(subject, :magenta)] + misses.map { |line| INDENT + line }
    end

    private def every_miss(member : Domain::Member) : Array(String)
      lines = [] of String
      placed = @trace.rules.flat_map { |traced| traced.rule.declarations.map { |declaration| Domain::Naming.kebab(Domain::Naming.pascal(declaration.value)) } }.uniq
      placed.each do |name|
        misses = @trace.rules.select { |traced| places?(traced.rule, name) }.flat_map { |traced| misses(traced, member) }
        next if misses.empty?

        lines << INDENT + @paint.style(name, :magenta)
        lines.concat(misses.map { |line| INDENT + line })
      end

      lines.empty? ? [INDENT + @paint.gray(EVERY_HIT)] : lines
    end

    # "why -> type Customer", the answer's kind green or red so the two read
    # apart at a glance.
    private def heading(member : Domain::Member, answer : {String, Colorize::ColorANSI}) : String
      word, color = answer

      [@paint.style(word, color, bold: true), @paint.arrow, @paint.style(member.label, :yellow, bold: true)].join(GAP)
    end

    private def places?(rule : Syntax::Rule, name : String, only_adds = false) : Bool
      rule.declarations.any? do |declaration|
        next false if only_adds && declaration.property != Baking::Compiler::ADD

        Domain::Naming.pascal(declaration.value) == Domain::Naming.pascal(name)
      end
    end

    private def no_misses(subject : String?, rules : Array(Baking::TracedRule)) : String
      return EVERY_HIT unless subject
      return "(no rule adds #{subject})" if rules.empty?

      "(every rule adding #{subject} hits)"
    end

    private def misses(traced : Baking::TracedRule, member : Domain::Member) : Array(String)
      rule = traced.rule
      where = @paint.link(@paint.gray(rule.position.to_s), rule.position)
      rule.misses(member).map do |index, failure|
        expected = failure.segments.chunk_while { |a, b| a[1] == b[1] }.join do |run|
          @paint.style(run.join(&.[0]), :cyan, bold: run.first[1], italic: true)
        end

        INDENT + [@paint.gray(traced.order), paths(rule, [index]), @paint.arrow, expected, @paint.arrow, where].join(GAP)
      end
    end

    # The rule's selectors: the active ones as is, the rest of the list gray,
    # with a comma gray unless it sits between two active ones.
    private def paths(rule : Syntax::Rule, active : Array(Int32)) : String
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
      return NO_ORDER + GAP + @paint.gray(entry.verb) unless rule

      symbol, color = VERBS[entry.verb]? || {entry.verb, Colorize::ColorANSI::Default}
      parts = [@paint.gray(entry.order.to_s), @paint.style(symbol, color), paths(rule, entry.paths)]
      rule.reason.try { |reason| parts << @paint.arrow << @paint.aside(reason) }
      parts << @paint.arrow << @paint.link(@paint.gray(rule.position.to_s), rule.position)

      parts.join(GAP)
    end

    private def overridden(entry : Baking::TraceEntry) : String
      rule = entry.rule
      return @paint.struck(INDENT * 2, [{NO_ORDER + GAP + entry.verb, nil}]) unless rule

      symbol = VERBS[entry.verb]?.try(&.[0]) || entry.verb
      arrow = GAP + @paint.arrow + GAP
      reason = rule.reason.try { |text| arrow + (@paint.enabled? ? text : %("#{text}")) }

      @paint.struck(INDENT * 2, [
        {"#{entry.order}#{GAP}#{symbol}#{GAP}#{rule.text}#{reason}#{arrow}", nil},
        {rule.position.to_s, rule.position},
      ] of {String, Position?})
    end

    private def matching(selector : Syntax::Selector) : Array(Domain::Member)
      @model.members.select { |member| selector.matches?(member) }
    end

    private def answer(lines : Array(String), selector : Syntax::Selector) : String
      lines.empty? ? "nothing matches #{selector.text}" : lines.join("\n")
    end
  end
end
