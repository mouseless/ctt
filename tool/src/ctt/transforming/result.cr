module Ctt::Transforming
  record Replay, program : Program, tree : Domain::Tree do
    def trace(nodes : Array(Domain::Node)) : Trace
      program.replay(tree.copy, nodes.map(&.index))
    end
  end

  class Result
    PLACE_SELECTOR        = "selector"
    PLACE_MISSES_SELECTOR = "misses-selector"
    PLACE_TARGET          = "target"

    PASS_SOURCE = Parsing::TokenNonterminals::TREE_SOURCE
    PASSES      = [PASS_SOURCE, "map", Parsing::TokenNonterminals::TREE_TARGET]

    PSEUDO = "::"

    REF_ID_THEN_SELECTOR = /\A([^\s>]+)(\s*>.*|\s.*)\z/m

    getter tree : Domain::Tree

    getter checks : RunChecks

    def initialize(@tree : Domain::Tree, @trace : Trace, @checks : RunChecks, @replay : Replay? = nil)
    end

    def export(name : String) : JSON::Any?
      @tree.to_json_any if name == PASS_SOURCE
    end

    def inspect(question : Output::Question, limit : Int32 = Output::Explainer::LIMIT) : Output::Answer
      target = question.target
      raise NotBuiltTargetError.new(PLACE_TARGET, target) unless target == PASS_SOURCE

      if at = question.location
        traced = @trace.rules.find(&.rule.position.==(at)) || raise NoRuleError.new(at)
        raise NoRuleError.new(at, only_nested: true) if traced.rule.only_nested

        reached = @tree.nodes.select { |node| node.attached? && traced.rule.reaches?(node) }
        return explainer.inspect_rule(question, traced, reached, limit, [] of Domain::Node) unless question.misses

        if reached.empty?
          return Output::Answer.new(question, [] of Output::NodeAnswer, unreached: unreached(traced.rule))
        end

        explained = misses_on(question, reached)
        judged = @replay.try(&.trace(explained || reached))

        return explainer(judged).inspect_rule(question, traced, reached, limit, explained)
      end

      pseudo, nodes, entries = nodes(question)
      return hinted(explainer.inspect(question, nodes, pseudo, limit, entries)) unless question.misses

      asked = nodes | entries.map(&.node)
      explained = misses_on(question, asked)
      judged = @replay.try(&.trace(explained || asked))
      hinted(explainer(judged).inspect(question, nodes, pseudo, limit, entries, explained))
    end

    private def unreached(rule : Syntax::Rule) : Output::Unreached
      named = rule.selectors.compact_map do |selector|
        selector.compounds.last.simple_selectors.find(&.is_a?(Selectors::TypeSelector))
      end.first?
      return Output::Unreached.new(node_type: named.name) if named

      Output::Unreached.new(attribute: rule.declarations.first.property)
    end

    private def misses_on(question : Output::Question, nodes : Array(Domain::Node)) : Array(Domain::Node)?
      text = question.misses_selector || return nil
      selector = Parsing::Parser.parse_selector(text, PLACE_MISSES_SELECTOR)

      nodes.select { |node| selector.matches?(node) }
    end

    private def nodes(question : Output::Question) : {String?, Array(Domain::Node), Array(Output::Entry)}
      if question.id
        ref_id, _, pseudo = question.selector.partition(PSEUDO)

        return {pseudo.presence, by_ref_id(ref_id), [] of Output::Entry}
      end

      selector = begin
        Parsing::Parser.parse_selector(question.selector, PLACE_SELECTOR)
      rescue error : Diagnostics::SheetError
        raise error if by_ref_id(question.selector.partition(PSEUDO)[0]).empty?

        raise error.with_hint(question.copy_with(id: true))
      end

      found = @tree.nodes.select { |node| node.attached? && selector.matches?(node) }

      {selector.compounds.last.pseudo_node.try(&.name), found, entries(selector)}
    end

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

    private def selector_hint(question : Output::Question) : Output::Question?
      found = question.selector.match(REF_ID_THEN_SELECTOR) || return step_hint(question)
      node = by_ref_id(found[1]).first? || return nil

      question.copy_with(selector: compounds(node) + found[2], id: false)
    end

    private def step_hint(question : Output::Question) : Output::Question?
      ref_id, _, pseudo = question.selector.partition(PSEUDO)
      owner_id, _, attribute = ref_id.rpartition(Domain::Id::SEPARATOR)
      owner = by_ref_id(owner_id).first? || return nil
      field = owner.node_type.field(attribute) || return nil
      return nil unless owner.node_type.held(field)

      step = "#{compounds(owner)}#{PSEUDO}#{Domain::Naming.kebab(field)} > *"
      question.copy_with(selector: pseudo.empty? ? step : "#{step}#{PSEUDO}#{pseudo}", id: false)
    end

    private def compounds(node : Domain::Node) : String
      own = "#{node.node_type.keyword}##{name(node.id)}"
      owner = node.owner
      return own unless owner

      "#{compounds(owner)} > #{own}"
    end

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
