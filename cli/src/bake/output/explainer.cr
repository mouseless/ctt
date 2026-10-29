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
    # Every add of a multiple annotation stands, until a removal.
    def why(selector : Syntax::Selector) : String
      lines = [] of String
      matching(selector).each do |member|
        lines << heading(member, ANSWERS.first)
        history = @trace.entries(member).group_by(&.subject)
        lines << INDENT + @paint.gray(NO_HITS) if history.empty?
        history.each do |subject, entries|
          lines << INDENT + @paint.style(subject, :magenta)
          standing = standing(entries)
          entries.reverse.each_with_index do |entry, index|
            lines << (index < standing ? INDENT * 2 + winner(entry) : overridden(entry))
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
      return asked_property(member, subject) if subject.includes?('.')

      rules = @trace.rules.select { |traced| places?(traced.rule, subject, only_adds: true) }
      misses = rules.flat_map { |traced| misses(traced, member) }
      misses = [INDENT + @paint.gray(no_misses(subject, rules))] if misses.empty?

      [INDENT + @paint.style(subject, :magenta)] + misses.map { |line| INDENT + line }
    end

    # `ui-route.path`: the rules that set the property and miss. An element
    # rule whose selector matches still misses a member without the
    # named, since there is nothing to configure.
    private def asked_property(member : Domain::Member, subject : String) : Array(String)
      named, property = subject.split('.', 2)
      rules = @trace.rules.select { |traced| sets?(traced.rule, named, property) }
      misses = rules.flat_map do |traced|
        traced = traced.copy_with(order: traced.configure)
        found = misses(traced, member)
        next found unless found.empty? && edits?(traced.rule, named)
        next found if Filters::AnnotationFilter.new(named, traced.rule.position).matches?(member)

        [missing(traced, member, named)]
      end
      misses = [INDENT + @paint.gray(no_setters(subject, rules))] if misses.empty?

      [INDENT + @paint.style(subject, :magenta)] + misses.map { |line| INDENT + line }
    end

    private def sets?(rule : Syntax::Rule, named : String, property : String) : Bool
      return rule.declarations.any?(&.property.==(property)) if edits?(rule, named)

      rule.declarations.any? do |declaration|
        declaration.property == Baking::Compiler::ADD && same?(declaration.value.text, named) &&
          declaration.block.any?(&.property.==(property))
      end
    end

    # The rule names the named as its element, to configure it.
    private def edits?(rule : Syntax::Rule, named : String) : Bool
      rule.selectors.first.compounds.last.element.try { |element| same?(element, named) } || false
    end

    private def same?(name : String, other : String) : Bool
      Domain::Names.id(name) == Domain::Names.id(other)
    end

    private def missing(traced : Baking::TracedRule, member : Domain::Member, named : String) : String
      rule = traced.rule
      failure = Filters::AnnotationFilter.new(named, rule.position).failure(member)

      INDENT + [@paint.gray(traced.order), paths(rule, rule.selectors.each_index.to_a), @paint.arrow, expectation(failure),
                @paint.arrow, @paint.link(@paint.gray(rule.position.to_s), rule.position)].join(GAP)
    end

    private def no_setters(subject : String, rules : Array(Baking::TracedRule)) : String
      return "(no rule sets #{subject})" if rules.empty?

      "(every rule setting #{subject} hits)"
    end

    private def every_miss(member : Domain::Member) : Array(String)
      lines = [] of String
      placed = @trace.rules.flat_map { |traced| traced.rule.declarations.map { |declaration| Domain::Naming.kebab(Domain::Naming.pascal(declaration.value.text)) } }.uniq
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

        Domain::Naming.pascal(declaration.value.text) == Domain::Naming.pascal(name)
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
        INDENT + [@paint.gray(traced.order), paths(rule, [index]), @paint.arrow, expectation(failure), @paint.arrow, where].join(GAP)
      end
    end

    # The expectation in cyan italics, its values bold.
    private def expectation(failure : Filters::Miss) : String
      failure.segments.chunk_while { |a, b| a[1] == b[1] }.join do |run|
        @paint.style(run.join(&.[0]), :cyan, bold: run.first[1], italic: true)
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
      return NO_ORDER + GAP + from_model(entry) unless rule

      symbol, color = VERBS[entry.verb]? || {entry.value || entry.verb, Colorize::ColorANSI::Green}
      parts = [@paint.gray(entry.order.to_s), @paint.style(symbol, color), paths(rule, entry.paths)]
      rule.reason.try { |reason| parts << @paint.arrow << @paint.aside(reason) }
      parts << @paint.arrow << @paint.link(@paint.gray(rule.position.to_s), rule.position)

      parts.join(GAP)
    end

    # How many of the newest entries still stand: one, or for a multiple
    # annotation every one since its last removal, that removal included.
    private def standing(entries : Array(Baking::TraceEntry)) : Int32
      return 1 unless entries.any?(&.multiple)

      newest_first = entries.reverse
      removal = newest_first.index { |entry| entry.verb == VERBS.keys.last }
      removal ? removal + 1 : newest_first.size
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
