module Ctt::Transforming
  struct Replay
    def history(nodes : Array(Trees::Node)) : History
      program.replay(tree.copy, nodes.map(&.index))
    end
  end

  class Result
    PLACE_SELECTOR        = "selector"
    PLACE_MISSES_SELECTOR = "misses-selector"
    PLACE_RULE_KIND       = "rule-kind"

    PSEUDO = "::"

    REF_ID_THEN_SELECTOR = /\A([^\s>]+)(\s*>.*|\s.*)\z/m

    def export(name : Trees::TreeName) : JSON::Any
      exported = name.tree(self)
      schema = exported.schema

      JSON::Any.new(Exports::TreeExport.new(schema, exported.nodes).exported(exported.json, schema.root))
    end

    def inspect(
      question : Output::Question,
      limit : Int32 = Output::Explainer::LIMIT,
    ) : Output::Answer
      rule_kind = question.rule_kind
      return inspect_map(question, limit) if rule_kind == RULE_KIND_MAP
      raise NotBuiltRuleKindError.new(PLACE_RULE_KIND, rule_kind) unless rule_kind == RULE_KIND_SOURCE

      if at = question.location
        traced = traced_at(at, Syntax::RulesKind::Source)

        reached = @source.nodes.select { |node| !node.removed? && traced.rule.reaches?(node) }
        return explainer.inspect_rule(question, traced, reached, limit, [] of Trees::Node) unless question.misses

        if reached.empty?
          return Output::Answer.new(question, [] of Output::NodeAnswer, unreached: unreached(traced.rule))
        end

        explained = misses_on(question, reached)
        judged = @replay.try(&.history(explained || reached))

        return explainer(judged).inspect_rule(question, traced, reached, limit, explained)
      end

      pseudo, nodes, entries = nodes(question)
      return hinted(explainer.inspect(question, nodes, pseudo, limit, entries)) unless question.misses

      asked = nodes | entries.map(&.anchor)
      explained = misses_on(question, asked)
      judged = @replay.try(&.history(explained || asked))
      hinted(explainer(judged).inspect(question, nodes, pseudo, limit, entries, explained))
    end

    private def inspect_map(question : Output::Question, limit : Int32) : Output::Answer
      map = Output::Explainer.new(@target, @history, @history, kind: Syntax::RulesKind::Map)
      if at = question.location
        traced = traced_at(at, Syntax::RulesKind::Map)
        walked = @target.root_node.try { |root| [root] + root.descendants } || @target.nodes
        reached = walked.select { |node| !node.removed? && traced.rule.reaches?(node) }
        return map.inspect_rule(question, traced, reached, limit, [] of Trees::Node) unless question.misses

        if reached.empty?
          return Output::Answer.new(question, [] of Output::NodeAnswer, unreached: unreached(traced.rule))
        end

        return map.inspect_rule(question, traced, reached, limit, misses_on(question, reached))
      end

      pseudo, found = question.id ? on_ref_id(question) : on_selector(question)
      explained = misses_on(question, found) if question.misses

      map.inspect_map(question, found, pseudo, limit, explained)
    end

    private def on_ref_id(question : Output::Question) : {String?, Array(Trees::Node)}
      ref_id, _, pseudo = question.selector.partition(PSEUDO)
      sources = by_ref_id(ref_id).to_set(&.object_id)
      found = @target.nodes.select do |node|
        !node.removed? && node.attachment.try { |attachment| sources.includes?(attachment.anchor.object_id) } || false
      end

      {pseudo.presence, found}
    end

    private def on_selector(question : Output::Question) : {String?, Array(Trees::Node)}
      selector = parse_selector(question.selector, PLACE_SELECTOR)
      found = @target.nodes.select { |node| !node.removed? && selector.matches?(node) }
      @target.root_node.try do |root|
        found.unshift(root) if selector.compounds.last.any_type? && selector.matches?(root)
      end

      {selector.compounds.last.pseudo_node.try(&.name), found}
    end

    private def traced_at(at : Position, kind : Syntax::RulesKind) : HistoryRule
      traced = @history.rules.find { |rule| rule.kind == kind && rule.rule.position == at } || raise NoRuleError.new(at)
      raise NoRuleError.new(at, only_nested: true) if traced.rule.only_nested

      traced
    end

    private def unreached(rule : Syntax::Rule) : Output::Unreached
      named = rule.selectors.compact_map do |selector|
        selector.compounds.last.simple_selectors.find(&.is_a?(Selectors::TypeSelector))
      end.first?
      return Output::Unreached.new(node_type: named.name) if named

      Output::Unreached.new(attribute: rule.declarations.first.property)
    end

    private def misses_on(question : Output::Question, nodes : Array(Trees::Node)) : Array(Trees::Node)?
      text = question.misses_selector || return nil
      selector = parse_selector(text, PLACE_MISSES_SELECTOR)

      nodes.select { |node| selector.matches?(node) }
    end

    private def nodes(question : Output::Question) : {String?, Array(Trees::Node), Array(Trees::Attachment)}
      if question.id
        ref_id, _, pseudo = question.selector.partition(PSEUDO)

        return {pseudo.presence, by_ref_id(ref_id), [] of Trees::Attachment}
      end

      selector = begin
        parse_selector(question.selector, PLACE_SELECTOR)
      rescue error : Diagnostics::SheetError
        raise error if by_ref_id(question.selector.partition(PSEUDO)[0]).empty?

        raise error.with_hint(question.copy_with(id: true))
      end

      found = @source.nodes.select { |node| !node.removed? && selector.matches?(node) }
      @source.root_node.try do |root|
        found.unshift(root) if selector.compounds.last.any_type? && selector.matches?(root)
      end

      {selector.compounds.last.pseudo_node.try(&.name), found, entries(selector)}
    end

    private def entries(selector : Syntax::Selector) : Array(Trees::Attachment)
      ending = Functions::Ending.new(selector)
      return [] of Trees::Attachment unless (ending.key || ending.every?) && selector.compounds.size > 1

      @source.nodes.select { |node| !node.removed? && ending.owner.matches?(node) }.flat_map do |node|
        entries = [] of Trees::Attachment
        ending.each_entry(node) { |entry| entries << entry }

        entries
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
      owner_id, _, attribute = ref_id.rpartition(Trees::Id::SEPARATOR)
      owner = by_ref_id(owner_id).first? || return nil
      held = owner.node_type.attribute_named(attribute) || return nil
      return nil unless held.attribute_type.node_type?

      step = "#{compounds(owner)}#{PSEUDO}#{held.key.naming.kebab} > *"
      question.copy_with(selector: pseudo.empty? ? step : "#{step}#{PSEUDO}#{pseudo}", id: false)
    end

    private def compounds(node : Trees::Node) : String
      own = "#{node.node_type.keyword}##{name(node.id)}"
      owner = node.owner
      return own unless owner && !owner.root?

      "#{compounds(owner)} > #{own}"
    end

    private def name(id : Trees::Id) : String
      id.generated? ? id.text : id.text.naming.selector_name
    end

    private def by_ref_id(ref_id : String) : Array(Trees::Node)
      @source.nodes.select { |node| !node.removed? && node.named?(ref_id) }
    end

    private def explainer(
      judged : History? = nil,
    ) : Output::Explainer
      Output::Explainer.new(@source, @history, judged || @history, @custom_attributes)
    end

    private def parse_selector(source : String, file : String) : Syntax::Selector
      tokenizer = Parsing::Tokenizer.new(source, file)
      parsers = Parsing::ParserRegistry.new(tokenizer.tokens)
      tokenizer.ended.try { |error| raise error }

      parsers.selector_list.parse_alone
    end
  end
end
