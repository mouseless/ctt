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

      if at = question.location
        rule = rule_at(at)
        return explainer.inspect_rule(question, rule) unless question.misses

        rule_parts = @trace.rules.select(&.rule.position.==(at))
        reached = @tree.nodes.select { |node| node.attached? && rule_parts.any?(&.rule.reaches?(node)) }
        explained = misses_on(question, reached)
        judged = @replay.try(&.trace(explained || reached))

        return explainer(judged).inspect_rule_misses(question, rule_parts, reached, limit, explained)
      end

      pseudo, nodes, entries = nodes(question)
      asked = nodes | entries.map(&.node)
      explained = misses_on(question, asked)
      judged = @replay.try(&.trace(explained || asked)) if question.misses
      hinted(explainer(judged).inspect(question, nodes, pseudo, limit, entries, explained))
    end

    private def misses_on(question : Output::Question, nodes : Array(Domain::Node)) : Array(Domain::Node)?
      text = question.misses_selector || return nil
      selector = Parsing::Parser.parse_selector(text, SELECTOR)

      nodes.select { |node| selector.matches?(node) }
    end

    private def rule_at(at : Position) : Syntax::Rule
      @trace.rules.find(&.rule.position.==(at)).try(&.rule) || raise NoRuleError.new(at)
    end

    # The attribute the pseudo-node names, and the nodes. A ref ID
    # names every node with it, overloads included. A selector that doesn't
    # parse but is a node's ref ID fails with a hint at `--id`.
    private def nodes(question : Output::Question) : {String?, Array(Domain::Node), Array(Output::Entry)}
      if question.id
        ref_id, _, pseudo = question.selector.partition(PSEUDO)

        return {pseudo.presence, by_ref_id(ref_id), [] of Output::Entry}
      end

      selector = begin
        Parsing::Parser.parse_selector(question.selector, SELECTOR)
      rescue error : Diagnostics::SheetError
        raise error if by_ref_id(question.selector.partition(PSEUDO)[0]).empty?

        raise error.with_hint(question.copy_with(id: true))
      end

      found = @tree.nodes.select { |node| node.attached? && selector.matches?(node) }

      {selector.compounds.last.pseudo_node.try(&.name), found, entries(selector)}
    end

    # A selector ending on `> #key`, after a node or its hash's `::x`, names
    # that hash's entries too, in every hash of values or marks the node has
    # when it names none.
    private def entries(selector : Syntax::Selector) : Array(Output::Entry)
      last = selector.compounds.last
      key = last.simple_selectors.first?.as?(Selectors::IdSelector)
      alone = last.simple_selectors.size == 1 && last.pseudo_node.nil? && last.combinator.is_a?(Syntax::Child)
      return [] of Output::Entry unless key && alone && selector.compounds.size > 1

      owner = Syntax::Selector.new(selector.compounds[0...-1], selector.text)
      named = owner.compounds.last.pseudo_node.try(&.name)
      @tree.nodes.select { |node| node.attached? && owner.matches?(node) }.flat_map do |node|
        node_type = node.node_type
        fields = named ? [node_type.field(named)].compact : node_type.hashes
        fields.select { |field| node_type.hash?(field) && !node_type.list?(field) }.flat_map do |field|
          keys = node.json[field]?.try(&.as_h?).try(&.keys) || [] of String

          keys.select { |found| key.key?(found) }.map { |found| Output::Entry.new(node, field, found) }
        end
      end
    end

    # Nothing matched: a selector that is a node's ref ID hints at `--id`, and
    # an `--id` starting with one, then a selector's rest, at the selector.
    private def hinted(answer : Output::Answer) : Output::Answer
      question = answer.question
      return answer unless answer.nodes.empty?

      hint = question.id ? selector_hint(question) : ref_id_hint(question)
      hint ? answer.copy_with(hint: hint) : answer
    end

    private def ref_id_hint(question : Output::Question) : Output::Question?
      return nil if by_ref_id(question.selector.partition(PSEUDO)[0]).empty?

      question.copy_with(id: true)
    end

    # `Customer > child` with `--id`: `node#customer > child`, without it.
    private def selector_hint(question : Output::Question) : Output::Question?
      found = question.selector.match(REF_ID_THEN_SELECTOR) || return step_hint(question)
      node = by_ref_id(found[1]).first? || return nil

      question.copy_with(selector: compounds(node) + found[2], id: false)
    end

    # `Customer/held::id` with `--id`, a child node named by the attribute
    # holding it, its ID generated: `node#customer::held > *::id`, without it.
    private def step_hint(question : Output::Question) : Output::Question?
      ref_id, _, pseudo = question.selector.partition(PSEUDO)
      owner_id, _, attribute = ref_id.rpartition(Domain::Id::SEPARATOR)
      owner = by_ref_id(owner_id).first? || return nil
      field = owner.node_type.field(attribute) || return nil
      return nil unless owner.node_type.held(field)

      step = "#{compounds(owner)}#{PSEUDO}#{Domain::Naming.kebab(field)} > *"
      question.copy_with(selector: pseudo.empty? ? step : "#{step}#{PSEUDO}#{pseudo}", id: false)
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
      id.generated? ? id.text : Domain::Naming.selector_name(id.text)
    end

    private def by_ref_id(ref_id : String) : Array(Domain::Node)
      @tree.nodes.select { |node| node.attached? && node.named?(ref_id) }
    end

    private def explainer(judged : Trace? = nil) : Output::Explainer
      Output::Explainer.new(@tree, @trace, judged || @trace)
    end
  end
end
