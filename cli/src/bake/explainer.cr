module Bake
  class Explainer
    STRIKE    = "~~"
    INDENT    = "  "
    NO_HITS   = "(no rules hit)"
    EVERY_HIT = "(every rule hits)"
    MISS      = "x"

    def initialize(@model : Model, @trace : Trace)
    end

    def why(selector : Selector) : String
      lines = [] of String
      matching(selector).each do |member|
        lines << member.label
        history = @trace.entries(member).group_by(&.subject)
        lines << INDENT + NO_HITS if history.empty?
        history.each do |subject, entries|
          lines << INDENT + subject
          entries.reverse.each_with_index do |entry, index|
            text = describe(entry)
            lines << INDENT * 2 + (index.zero? ? text : STRIKE + text + STRIKE)
          end
        end
      end

      answer(lines, selector)
    end

    def why_not(selector : Selector) : String
      lines = [] of String
      matching(selector).each do |member|
        lines << member.label
        misses = @trace.rules.compact_map do |rule|
          failure = rule.failure(member)
          failure && "#{INDENT}#{rule.position}  #{rule.text}  #{MISS} #{failure}"
        end
        lines.concat(misses.empty? ? [INDENT + EVERY_HIT] : misses)
      end

      answer(lines, selector)
    end

    private def matching(selector : Selector) : Array(Member)
      @model.members.select { |member| selector.matches?(member) }
    end

    private def answer(lines : Array(String), selector : Selector) : String
      lines.empty? ? "nothing matches #{selector.text}" : lines.join("\n")
    end

    private def describe(entry : TraceEntry) : String
      rule = entry.rule
      return entry.verb unless rule
      reason = rule.reason

      "#{entry.verb}  #{rule.position}  #{rule.text}#{reason ? %(  "#{reason}") : ""}"
    end
  end
end
