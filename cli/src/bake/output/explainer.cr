module Bake::Output
  # Answers inspect's question from a run's trace: each attribute's hits and,
  # when asked, its misses, in one list, newest first.
  class Explainer
    REMOVED = "removed"
    ADDED   = "added"
    # Lines an answer stops at, hits and misses together.
    LIMIT = 1000

    # `judged` holds how changing rules found the nodes when they ran: a
    # replay's trace, when misses are asked for.
    def initialize(@tree : Domain::Tree, @trace : Baking::Trace, @judged : Baking::Trace = @trace)
    end

    # Names come in the order they first changed, then the one asked about,
    # even without lines, then with misses those that only missed. `pseudo`
    # is the attribute the selector's pseudo-element names, or the question's
    # property.
    #
    # It stops at `limit` lines: what's left isn't built, and a name cut short
    # loses its rule count, so it gets no note.
    def inspect(question : Question, nodes : Array(Domain::Node), pseudo : String?, limit : Int32 = LIMIT) : Answer
      asked = pseudo || question.property
      left = limit
      answers = [] of NodeAnswer
      nodes.each do |node|
        return Answer.new(question, answers, stopped: limit) if left <= 0

        hits = @trace.entries(node).group_by(&.subject).select { |name, _| asked.nil? || same?(name, asked) }
        names = hits.keys | (asked ? [asked] : [] of String)
        names |= missed_names(node, asked) if question.misses
        kept = [] of NameAnswer
        names.each do |name|
          if left <= 0
            answers << NodeAnswer.new(node, kept)
            return Answer.new(question, answers, stopped: limit)
          end

          found = answer(node, name, hits[name]? || [] of Baking::TraceEntry, question.misses)
          found = found.copy_with(lines: found.lines.first(left), rules: nil) if found.lines.size > left
          left -= found.lines.size
          kept << found
        end
        answers << NodeAnswer.new(node, kept)
      end

      Answer.new(question, answers)
    end

    # The nodes a rule touched, each with the full history of every name it
    # touched, so its lines show winning or struck under what beat them; only
    # `property`'s when given.
    def inspect_rule(question : Question, rule : Syntax::Rule) : Answer
      nodes = @tree.nodes.compact_map do |node|
        entries = @trace.entries(node).group_by(&.subject)
        names = entries.keys.select do |name|
          entries[name].any?(&.rule.==(rule)) && (question.property.nil? || name == question.property)
        end
        next if names.empty?

        NodeAnswer.new(node, names.map { |name| answer(node, name, entries[name], false) })
      end

      Answer.new(question, nodes)
    end

    # A list's value once `empty` or `none` gave it, as a line records it.
    EMPTIED = {"[]", "null"}

    # The hits and, with misses, the rules that missed, sorted by where each
    # ran, newest first. A mark or a child node is added, any other attribute
    # edited.
    private def answer(
      node : Domain::Node,
      name : String,
      entries : Array(Baking::TraceEntry),
      misses : Bool,
    ) : NameAnswer
      lines = history(entries, node.kind.field(name).try { |field| node.kind.items.has_key?(field) } || false)
      edited = !node.kind.mark?(name) && !node.kind.node?(name)
      return NameAnswer.new(name, has?(node, name), nil, lines, edited) unless misses

      rules, missed = misses_of(node, name)
      merged = (lines + missed).each_with_index.to_a.sort_by! { |line, index| {-rank(line), index} }.map(&.[0])

      NameAnswer.new(name, has?(node, name), rules, merged, edited)
    end

    # The newest first; only it stands, the rest overridden. On a list,
    # every add since it was last emptied or removed stands, that too.
    private def history(entries : Array(Baking::TraceEntry), list : Bool) : Array(Line)
      newest = entries.reverse
      last = list ? newest.index { |entry| EMPTIED.includes?(entry.value) } || newest.size - 1 : 0

      newest.map_with_index { |entry, index| HistoryLine.new(index <= last, entry).as(Line) }
    end

    private def rank(line : Line) : Int32
      case line
      in HistoryLine then line.entry.rank
      in MissLine    then line.rank
      end
    end

    # The attributes of the node's kind that rules would have given and
    # missed, or only the one asked about.
    private def missed_names(node : Domain::Node, asked : String?) : Array(String)
      given = @trace.rules.flat_map { |traced| given(traced.rule) + in_blocks(traced.rule, node) }
      candidates = given.select { |name| node.kind.field(name) && (asked.nil? || same?(name, asked)) }.uniq

      candidates.reject { |name| misses_of(node, name)[1].empty? }
    end

    # The attributes a rule's declarations give.
    private def given(rule : Syntax::Rule) : Array(String)
      rule.declarations.map(&.property)
    end

    # What a rule's child node blocks give the node, when it's the child
    # node an attribute holds: `child: { path: "x"; }` gives `path`.
    private def in_blocks(rule : Syntax::Rule, node : Domain::Node) : Array(String)
      attribute = node.attribute || return [] of String

      rule.declarations.flat_map do |declaration|
        next [] of String unless declaration.value.kind.block? && same?(declaration.property, attribute)

        declaration.block.map(&.property)
      end
    end

    # How many rules would give `name`, and those that missed the node. A
    # block gives a child node its attributes when its rule hits the owner,
    # so its misses are the owner's, at the configure order.
    private def misses_of(node : Domain::Node, name : String) : {Int32, Array(Line)}
      rules = @trace.rules.select { |traced| given(traced.rule).any? { |own| same?(own, name) } }
      missed = rules.flat_map { |traced| misses(traced, node) }
      owner = node.owner
      return {rules.size, missed} unless owner

      blocks = @trace.rules.select { |traced| in_blocks(traced.rule, node).any? { |own| same?(own, name) } }
      configured = blocks.flat_map do |traced|
        misses(traced.copy_with(order: traced.configure), owner)
      end

      {rules.size + blocks.size, missed + configured}
    end

    # As the rule found the node when it ran.
    private def misses(traced : Baking::TracedRule, node : Domain::Node) : Array(Line)
      found = @judged.misses(traced.rule, node) || traced.rule.misses(node)
      rank = @trace.rank(traced.rule)

      found.map { |index, failure| MissLine.new(traced.rule, traced.order, [index], failure, rank).as(Line) }
    end

    # Whether the node has the attribute when the run ends: a mark while
    # it's truthy.
    private def has?(node : Domain::Node, name : String) : Bool
      return Filters::FieldFilter.truthy?(node.field(name)) if node.kind.mark?(name)

      !node.field(name).nil?
    end

    private def same?(name : String, other : String) : Bool
      Domain::Names.id(name) == Domain::Names.id(other)
    end
  end
end
