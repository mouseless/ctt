module Ctt::Output
  class Inspection
    PLACE_SELECTOR        = "selector"
    PLACE_MISSES_SELECTOR = "misses-selector"

    PSEUDO = "::"
    ENTRY  = '>'

    REF_ID_THEN_SELECTOR = /\A([^\s>]+)(\s*>.*|\s.*)\z/m
    CASED_ID             = /#([\w-]*[A-Z][\w-]*)/

    @short_names : Selectors::ShortNames?

    def initialize(
      @result : Transforming::Result, @question : Diagnostics::Question,
      @limit : Int32 = Explainer::LIMIT,
    )
    end

    def answer : Answer
      ref_id_answer.try { |answered| return answered }

      case @question.rule_kind
      when Transforming::Result::RULE_KIND_SOURCE then source_answer
      when Transforming::Result::RULE_KIND_MAP    then target_answer(Syntax::RulesKind::Map)
      else                                             target_answer(Syntax::RulesKind::Target)
      end
    end

    private def ref_id_answer : Answer?
      question = @question
      return nil if question.id || question.location

      found = question.selector.match(REF_ID_THEN_SELECTOR) || return nil
      begin
        parse_selector(question.selector, PLACE_SELECTOR)

        return nil
      rescue Diagnostics::SheetError
      end
      source = by_ref_id(found[1]).first? || return nil

      own = question.rule_kind == Transforming::Result::RULE_KIND_SOURCE ? compounds(source) : target_compound(source)
      own.try do |selector|
        Answer.new(question, [] of NodeAnswer).copy_with(hint: question.copy_with(selector: selector + found[2]))
      end
    end

    private def target_compound(source : Trees::Node) : String?
      built = @result.target.nodes.find { |node| !node.removed? && node.attachment.try(&.anchor).same?(source) }
      return nil unless built

      "#{built.node_type.keyword}##{name(source.id)}"
    end

    private def source_answer : Answer
      question = @question
      if at = question.location
        traced = traced_at(at, Syntax::RulesKind::Source)

        reached = @result.source.nodes.select { |node| !node.removed? && traced.rule.reaches?(node) }
        return explainer.inspect_rule(question, traced, reached, @limit, [] of Trees::Node) unless question.misses

        if reached.empty?
          return Answer.new(question, [] of NodeAnswer, unreached: unreached(traced.rule))
        end

        explained = misses_on(reached)
        judged = @result.replay.try(&.history(explained || reached))

        return explainer(judged).inspect_rule(question, traced, reached, @limit, explained)
      end

      pseudo, nodes, entries = source_nodes
      return hinted(explainer.inspect(question, nodes, pseudo, @limit, entries)) unless question.misses

      asked = nodes | entries.map(&.anchor)
      explained = misses_on(asked)
      judged = @result.replay.try(&.history(explained || asked))
      hinted(explainer(judged).inspect(question, nodes, pseudo, @limit, entries, explained))
    end

    private def target_answer(kind : Syntax::RulesKind) : Answer
      question = @question
      target = @result.target
      history = @result.history
      explaining = Explainer.new(target, history, history, @result.custom_attributes, kind: kind)
      if at = question.location
        traced = traced_at(at, kind)
        walked = target.root_node.try { |root| [root] + root.descendants } || target.nodes
        reached = walked.select { |node| !node.removed? && traced.rule.reaches?(node) }
        return explaining.inspect_rule(question, traced, reached, @limit, [] of Trees::Node) unless question.misses

        if reached.empty?
          return Answer.new(question, [] of NodeAnswer, unreached: unreached(traced.rule))
        end

        return explaining.inspect_rule(question, traced, reached, @limit, misses_on(reached))
      end

      pseudo, found, entries = question.id ? on_ref_id : on_selector(target.index)
      explained = misses_on(found | entries.map(&.anchor)) if question.misses
      return explaining.inspect_map(question, found, pseudo, @limit, explained) if kind.map?

      answered = explaining.inspect(question, found, pseudo, @limit, entries, explained)
      return answered unless answered.nodes.any?(&.names.any?(&.unattached))

      answered.copy_with(hint: question.copy_with(rule_kind: Transforming::Result::RULE_KIND_MAP))
    end

    private def on_ref_id : {String?, Array(Trees::Node), Array(Trees::Attachment)}
      ref_id, _, pseudo = @question.selector.partition(PSEUDO)
      sources = by_ref_id(ref_id).to_set(&.object_id)
      found = @result.target.nodes.select do |node|
        !node.removed? && node.attachment.try { |attachment| sources.includes?(attachment.anchor.object_id) } || false
      end

      {pseudo.presence, found, [] of Trees::Attachment}
    end

    private def on_selector(index : Transforming::NodeIndex) : {String?, Array(Trees::Node), Array(Trees::Attachment)}
      selector = computed(asked_selector)
      found = Selectors::Search.new(index).hits(selector)

      {selector.compounds.last.pseudo_node.try(&.name), found, entries(selector, index)}
    end

    private def traced_at(at : Position, kind : Syntax::RulesKind) : Transforming::HistoryRule
      traced = @result.history.rules.find { |rule| rule.kind == kind && rule.rule.position == at }
      raise Transforming::NoRuleError.new(at) unless traced
      if traced.rule.only_nested
        raise Transforming::NoRuleError.new(at, "no rule starts here; its block holds only nested rules")
      end
      raise Transforming::NoRuleError.new(at, "an error rule starts here; it gives no attribute") if traced.rule.error

      traced
    end

    private def unreached(rule : Syntax::Rule) : Unreached
      named = rule.selectors.compact_map do |selector|
        selector.compounds.last.simple_selectors.compact_map(&.node_type_name).first?
      end.first?
      return Unreached.new(node_type: named) if named

      Unreached.new(attribute: rule.declarations.first.property)
    end

    private def misses_on(nodes : Array(Trees::Node)) : Array(Trees::Node)?
      text = @question.misses_selector || return nil
      selector = parse_selector(text, PLACE_MISSES_SELECTOR)

      nodes.select { |node| selector.matches?(node) }
    end

    private def source_nodes : {String?, Array(Trees::Node), Array(Trees::Attachment)}
      if @question.id
        ref_id, _, pseudo = @question.selector.partition(PSEUDO)
        nodes = by_ref_id(ref_id)
        return {pseudo.presence, nodes, [] of Trees::Attachment} unless pseudo.includes?(ENTRY)

        held = nodes.flat_map do |node|
          entries(parse_selector("#{compounds(node)}#{PSEUDO}#{pseudo}", PLACE_SELECTOR), @result.source.index)
        end

        return {nil, [] of Trees::Node, held}
      end

      on_selector(@result.source.index)
    end

    private def entries(selector : Syntax::Selector, index : Transforming::NodeIndex?) : Array(Trees::Attachment)
      ending = Functions::Ending.new(selector)
      return [] of Trees::Attachment unless (ending.key || ending.every?) && selector.compounds.size > 1

      Selectors::Search.new(index).hits(ending.owner).flat_map do |node|
        entries = [] of Trees::Attachment
        ending.each_entry(node) { |entry| entries << entry }

        entries
      end
    end

    private def hinted(answer : Answer) : Answer
      question = answer.question
      return answer unless answer.nodes.empty?

      hint = question.id ? selector_hint(question) : ref_id_hint(question)
      hint ? answer.copy_with(hint: hint) : answer
    end

    private def ref_id_hint(question : Diagnostics::Question) : Diagnostics::Question?
      return nil if by_ref_id(question.selector.partition(PSEUDO)[0]).empty?

      question.copy_with(id: true)
    end

    private def selector_hint(question : Diagnostics::Question) : Diagnostics::Question?
      found = question.selector.match(REF_ID_THEN_SELECTOR) || return step_hint(question)
      node = by_ref_id(found[1]).first? || return nil

      question.copy_with(selector: compounds(node) + found[2], id: false)
    end

    private def step_hint(question : Diagnostics::Question) : Diagnostics::Question?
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
      @result.source.nodes.select { |node| !node.removed? && node.named?(ref_id) }
    end

    private def explainer(
      judged : Transforming::History? = nil,
    ) : Explainer
      Explainer.new(@result.source, @result.history, judged || @result.history, @result.custom_attributes)
    end

    private def computed(selector : Syntax::Selector) : Syntax::Selector
      return selector unless selector.computed?

      source = @result.source
      root = source.root_node || return selector
      config = @result.replay.try(&.program.config) || {} of String => Trees::Value

      selector.bound(Functions::Context.new(root, root, Functions::Earlier.new, root, source.index, config: config))
    end

    private def asked_selector : Syntax::Selector
      parse_selector(@question.selector, PLACE_SELECTOR)
    rescue error : Diagnostics::SheetError
      hint = ref_id_hint(@question) || kebab_hint(@question) || raise error

      raise error.with_hint(hint)
    end

    private def kebab_hint(question : Diagnostics::Question) : Diagnostics::Question?
      selector = question.selector.gsub(CASED_ID) { "##{$1.naming.kebab}" }
      return nil if selector == question.selector

      parse_selector(selector, PLACE_SELECTOR)
      question.copy_with(selector: selector)
    rescue Diagnostics::SheetError
      nil
    end

    private def parse_selector(source : String, file : String) : Syntax::Selector
      tokenizer = Parsing::Tokenizer.new(source, file)
      parsers = Parsing::ParserRegistry.new(tokenizer.tokens)
      tokenizer.ended.try { |error| raise error }

      selector = parsers.selector_list.parse_alone
      selector = Selectors::TargetReads.new.resolve(selector) unless source_asked?

      short_names.resolve(selector)
    end

    private def source_asked? : Bool
      @question.rule_kind == Transforming::Result::RULE_KIND_SOURCE
    end

    private def short_names : Selectors::ShortNames
      @short_names ||= short_names(Schemas::InlineTypes.new(@result.source.schema.keywords.to_set))
    end

    private def short_names(source : Schemas::InlineTypes) : Selectors::ShortNames
      return Selectors::ShortNames.new(source, nil) if source_asked?

      Selectors::ShortNames.new(Schemas::InlineTypes.new(@result.target.schema.keywords.to_set), source)
    end
  end
end
