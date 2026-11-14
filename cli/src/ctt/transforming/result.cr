module Ctt::Transforming
  # A traced run's program and its tree as it was before, to run again for
  # misses, watching only the nodes asked about: snapshotting every node
  # for every changing rule would cost rules × nodes.
  record Replay, program : Program, tree : Domain::Tree do
    def trace(nodes : Array(Domain::Node)) : Trace
      program.replay(tree.copy, nodes.map(&.index))
    end
  end

  # What a run made, in memory: Write turns it into files, or inspect answers
  # from it.
  class Result
    # Where a selector that doesn't parse says the error is.
    SELECTOR = "selector"
    # Where a target that isn't built yet says the error is.
    TARGET  = "target"
    SOURCE  = Parsing::TokenNonterminals::SOURCE
    TARGETS = [SOURCE, "map", Parsing::TokenNonterminals::TARGET]
    PSEUDO  = "::"

    # A ref ID, then a selector's rest after a space or a `>`: `Customer > child`.
    REF_ID_THEN_SELECTOR = /\A([^\s>]+)(\s*>.*|\s.*)\z/m

    getter tree : Domain::Tree

    # What the run found wrong, checked by a build in full and by inspect
    # for the rules' errors only.
    getter checks : RunChecks

    def initialize(@tree : Domain::Tree, @trace : Trace, @checks : RunChecks, @replay : Replay? = nil)
    end

    # What an export writes; nil for one this run can't produce yet.
    def export(name : String) : JSON::Any?
      @tree.to_json_any if name == SOURCE
    end

    # What hit the nodes the selector names and, with `misses`, what
    # didn't; for a rule's location, every node it touched.
    def inspect(question : Output::Question, limit : Int32 = Output::Explainer::LIMIT) : Output::Answer
      target = question.target
      raise NotBuiltTargetError.new(TARGET, target) unless target == SOURCE

      if at = location(question.selector, question.id)
        raise Diagnostics::NotSupportedError.new(at, "--misses on a rule") if question.misses

        return explainer.inspect_rule(question, rule_at(at))
      end

      pseudo, nodes = nodes(question)
      judged = @replay.try(&.trace(nodes)) if question.misses
      hinted(explainer(judged).inspect(question, nodes, pseudo, limit))
    end

    # `file:line:column`, a rule's location: what a selector, whose node types start
    # with a letter, never ends with. Never one with `id`.
    private def location(selector : String, id : Bool) : Position?
      return nil if id

      rest, _, column = selector.rpartition(':')
      file, _, line = rest.rpartition(':')
      return nil if file.empty?

      line.to_i?.try { |row| column.to_i?.try { |col| Position.new(file, row, col) } }
    end

    private def rule_at(at : Position) : Syntax::Rule
      @trace.rules.find(&.rule.position.==(at)).try(&.rule) || raise NoRuleError.new(at)
    end

    # The attribute the pseudo-node names, and the nodes. A ref ID
    # names every node with it, overloads included. A selector that doesn't
    # parse but is a node's ref ID fails with a hint at `--id`.
    private def nodes(question : Output::Question) : {String?, Array(Domain::Node)}
      if question.id
        ref_id, _, pseudo = question.selector.partition(PSEUDO)

        return {pseudo.presence, by_ref_id(ref_id)}
      end

      selector = begin
        Parsing::Parser.parse_selector(question.selector, SELECTOR)
      rescue error : Diagnostics::SheetError
        raise error if by_ref_id(question.selector.partition(PSEUDO)[0]).empty?

        raise error.with_hint(id_hint(question))
      end

      found = @tree.nodes.select { |node| node.attached? && selector.matches?(node) }

      {selector.compounds.last.pseudo_node.try(&.name), found}
    end

    # Nothing matched: a selector that is a node's ref ID hints at `--id`, and
    # an `--id` starting with one, then a selector's rest, at the selector.
    private def hinted(answer : Output::Answer) : Output::Answer
      question = answer.question
      return answer unless answer.nodes.empty?

      hint = question.id ? selector_hint(question) : ref_id_hint(question)
      hint ? answer.copy_with(hint: hint) : answer
    end

    private def ref_id_hint(question : Output::Question) : Diagnostics::AskInspect?
      return nil if by_ref_id(question.selector.partition(PSEUDO)[0]).empty?

      id_hint(question)
    end

    # `Customer > child` with `--id`: `node#customer > child`, without it.
    private def selector_hint(question : Output::Question) : Diagnostics::AskInspect?
      found = question.selector.match(REF_ID_THEN_SELECTOR) || return nil
      node = by_ref_id(found[1]).first? || return nil

      Diagnostics::AskInspect.new(question.target, compounds(node) + found[2], misses: question.misses)
    end

    # The node's compound selector, after its owners': `node#customer`.
    private def compounds(node : Domain::Node) : String
      own = "#{node.node_type.keyword}##{name(node.id)}"
      owner = node.owner
      return own unless owner

      "#{compounds(owner)} > #{own}"
    end

    # An ID as a selector writes it: kebab-cased where that finds it, a
    # generated one whole, anything else in backticks.
    private def name(id : Domain::Id) : String
      return id.text if id.generated?

      kebab = Domain::Naming.kebab(id.text)
      return kebab if kebab.matches?(/\A[a-z][a-z0-9-]*\z/) && Domain::Naming.key(kebab) == Domain::Naming.key(id.text)

      "`#{id.text}`"
    end

    private def id_hint(question : Output::Question) : Diagnostics::AskInspect
      Diagnostics::AskInspect.new(
        question.target,
        question.selector,
        id: true,
        misses: question.misses,
      )
    end

    private def by_ref_id(ref_id : String) : Array(Domain::Node)
      @tree.nodes.select { |node| node.attached? && node.named?(ref_id) }
    end

    private def explainer(judged : Trace? = nil) : Output::Explainer
      Output::Explainer.new(@tree, @trace, judged || @trace)
    end
  end
end
