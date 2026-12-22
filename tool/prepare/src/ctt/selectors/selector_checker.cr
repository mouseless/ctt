module Ctt::Selectors
  class SelectorChecker
    PSEUDO_NODE_MARKER = "::"
    MARKER_SIZE        = 1

    ANY_NODE_TYPE = "*"

    def self.node_type_of(compound : Syntax::Compound) : String
      compound.find(Selectors::TypeSelector).try(&.name) || compound.find(Selectors::ItemSelector).try(&.type) ||
        ANY_NODE_TYPE
    end

    def self.root?(compound : Syntax::Compound) : Bool
      compound.root? && node_type_of(compound) == ANY_NODE_TYPE
    end

    @node_types : Set(String)

    getter schema : Schemas::Schema
    property custom_attributes = Attributes::CustomAttributes.new
    property read_source : Schemas::Schema? = nil
    getter warnings = [] of Diagnostics::Diagnostic
    property allowed = Set(String).new
    getter attached_sources = Functions::AttachedSources.new
    @current : Schemas::NodeType? = nil
    @selecting = false
    @item : Functions::Given? = nil
    @content : Functions::Given? = nil
    @target_side = false

    def initialize(@schema : Schemas::Schema)
      @node_types = @schema.keywords.to_set
    end

    def check(rule : Syntax::Rule) : Nil
      rule.selectors.each do |selector|
        check_places(rule, selector)
        check_rule_selector(selector)
      end
    end

    def check_selectors(rule : Syntax::Rule) : Nil
      rule.selectors.each { |selector| check_rule_selector(selector) }
    end

    private def check_rule_selector(selector : Syntax::Selector) : Nil
      check_target_reads(selector) if read_source
      check_selector(selector, current: current_of(selector))
    end

    private def check_places(rule : Syntax::Rule, selector : Syntax::Selector) : Nil
      hash = selector.compounds[-2]?.try(&.pseudo_node)
      if hash && Functions::Ending.new(selector).entries_only?(self)
        rule.declarations
          .find { |syntax| syntax.property != Syntax::Declaration::CONTENT }
          .try do |syntax|
            place = "#{hash.name} > #{selector.compounds.last}"
            raise PlaceAttributeError.new(syntax.position, place, syntax.property)
          end
      end

      selector.compounds.last.pseudo_node.try do |part|
        next if rule.declarations.empty?

        rule.declarations
          .find { |syntax| syntax.property != Syntax::Declaration::CONTENT }
          .try do |syntax|
            raise PlaceAttributeError.new(syntax.position, part.name, syntax.property)
          end

        raise Diagnostics::NotSupportedError.new(part.position, "::#{part.name}")
      end
    end

    private def current_of(selector : Syntax::Selector) : Schemas::NodeType?
      named = named_type_of(selector)
      source = read_source || return named
      keyword = named.try { |type| attached_sources.of_node_type(type.keyword).try(&.node) } || return nil

      source.node_type(keyword)
    end

    private def check_target_reads(selector : Syntax::Selector) : Nil
      selector.compounds.each do |compound|
        case combinator = compound.combinator
        when Syntax::Cross   then raise SourceOnlySelectorError.new(combinator.position, "->")
        when Syntax::Sibling then raise SourceOnlySelectorError.new(combinator.position, "~")
        end
      end
    end

    def given_on(rule : Syntax::Rule, & : Schemas::NodeType -> T?) : T? forall T
      rule.selectors.each do |selector|
        node_types_of(selector).each do |node_type|
          found = yield node_type
          return found unless found.nil?
        end
      end
    end

    def node_types_of(selector : Syntax::Selector) : Array(Schemas::NodeType)
      named_type_of(selector).try { |named| return [named] }

      found = members_of(families(selector.compounds.last)) || @schema.node_types_and_root
      held = held_keywords(selector) || return found

      found.select { |node_type| held.includes?(node_type.keyword) }
    end

    private def held_keywords(selector : Syntax::Selector) : Set(String)?
      at = selector.compounds.size - 1
      return nil if at == 0

      part = selector.compounds[at - 1].pseudo_node
      owners = node_type_of(selector, at - 1).try { |owner| [owner] }
      owners ||= @schema.node_types_and_root.select(&.attribute_named(part.name)) if part
      owners || return nil
      attributes = owners.flat_map do |owner|
        part ? [owner.attribute_named(part.name)].compact : owner.attributes.values
      end
      held = attributes.flat_map { |attribute| @schema.node_types(attribute) }
      return nil if held.empty?

      held_below(held, selector.compounds[at].combinator)
    end

    private def held_below(held : Array(Schemas::NodeType), combinator : Syntax::Child) : Set(String)?
      held.map(&.keyword).to_set
    end

    private def held_below(held : Array(Schemas::NodeType), combinator : Syntax::Descendant) : Set(String)?
      reached = held.map(&.keyword).to_set
      pending = held.dup
      while node_type = pending.pop?
        node_type.attributes.each_value do |attribute|
          @schema.node_types(attribute).each { |child| pending << child if reached.add?(child.keyword) }
        end
      end

      reached
    end

    private def held_below(held : Array(Schemas::NodeType), combinator : Syntax::Cross | Syntax::Sibling) : Set(String)?
      nil
    end

    def families(
      compound : Syntax::Compound,
      kind : Selectors::MemberSelector.class = Selectors::FamilySelector,
    ) : Array(Selectors::MemberSelector)
      compound.simple_selectors.compact_map do |simple_selector|
        simple_selector.as(Selectors::MemberSelector) if simple_selector.class == kind
      end
    end

    def members_of(
      families : Array(Selectors::MemberSelector),
      schema : Schemas::Schema = @schema,
    ) : Array(Schemas::NodeType)?
      return nil if families.empty?

      schema.node_types.values.select { |node_type| families.all? { |family| node_type.member_of?(family.id) } }
    end

    def members_holding(
      families : Array(Selectors::MemberSelector), members : Array(Schemas::NodeType), name : String, at : Position,
      & : Schemas::NodeType -> Bool
    ) : Array(Schemas::NodeType)
      holding, lacking = members.partition { |member| yield member }
      if holding.empty?
        raise NoMemberAttributeError.new(at, families.first.name, name, members.flat_map(&.attribute_names).uniq)
      end
      lacking.each do |member|
        warn(Attributes::UnknownAttributeError.new(at, member.keyword, name, member.attribute_names))
      end

      holding
    end

    def named_type_of(selector : Syntax::Selector) : Schemas::NodeType?
      last = selector.compounds.last
      return @schema.root if SelectorChecker.root?(last)
      return node_type_of(selector) if last.simple_selectors.any?(Selectors::ItemSelector)

      @schema.node_type(SelectorChecker.node_type_of(last))
    end

    def node_type_of(
      selector : Syntax::Selector,
      at : Int32 = selector.compounds.size - 1,
    ) : Schemas::NodeType?
      compound = selector.compounds[at]
      return @schema.root if SelectorChecker.root?(compound)

      name = SelectorChecker.node_type_of(compound)
      return @schema.node_type(name) unless name == ANY_NODE_TYPE && at > 0

      part = selector.compounds[at - 1].pseudo_node || return nil
      owner = node_type_of(selector, at - 1) || return nil
      attribute = owner.attribute_named(part.name)
      return parent(@schema, owner, part.name, compound.combinator) unless attribute

      reached = reached(attribute, compound.combinator)

      reached.first if reached.size == 1
    end

    private def reached(attribute : Attributes::Attribute, combinator : Syntax::Child) : Array(Schemas::NodeType)
      @schema.node_types(attribute)
    end

    private def reached(attribute : Attributes::Attribute, combinator : Syntax::Cross) : Array(Schemas::NodeType)
      @schema.pointed(attribute)
    end

    private def reached(
      attribute : Attributes::Attribute,
      combinator : Syntax::Descendant | Syntax::Sibling,
    ) : Array(Schemas::NodeType)
      [] of Schemas::NodeType
    end

    private def parent(
      schema : Schemas::Schema,
      owner : Schemas::NodeType,
      name : String,
      combinator : Syntax::Cross,
    ) : Schemas::NodeType?
      schema.parent(owner, name)
    end

    private def parent(
      schema : Schemas::Schema,
      owner : Schemas::NodeType,
      name : String,
      combinator : Syntax::Child | Syntax::Descendant | Syntax::Sibling,
    ) : Schemas::NodeType?
      nil
    end

    def ends_on_item_of_values?(selector : Syntax::Selector) : Bool
      at = selector.compounds.size - 2
      return false if at < 0 || SelectorChecker.node_type_of(selector.compounds.last) != ANY_NODE_TYPE

      part = selector.compounds[at].pseudo_node || return false

      @schema.node_types_for(node_type_of(selector, at)).any? do |owner|
        owner.attribute_named(part.name).try(&.holds_values?) || false
      end
    end

    def check_selector(
      selector : Syntax::Selector,
      scope : Schemas::NodeType? = nil,
      current : Schemas::NodeType? = scope,
      selecting : Bool = false,
      item : Functions::Given? = nil,
      target_side : Bool = @target_side,
      content : Functions::Given? = nil,
    ) : Nil
      outer = @current
      outer_selecting = @selecting
      outer_item = @item
      outer_content = @content
      outer_target_side = @target_side
      @current = current
      @selecting = selecting
      @item = item if item
      @content = content if content
      @target_side = target_side
      selector.compounds.each_with_index do |compound, at|
        check_node_types(compound.simple_selectors)
        check_operands(compound.simple_selectors, node_type_of(selector, at))
        check_attributes(compound)
        check_step(selector, at)
        check_cross(selector, at, scope)
        check_paths(selector, at)
        check_counted_values(selector, at)
        check_items(selector, at)
      end
      @current = outer
      @selecting = outer_selecting
      @item = outer_item
      @content = outer_content
      @target_side = outer_target_side
    end

    private def check_operands(
      simple_selectors : Array(Selectors::SimpleSelector),
      tested : Schemas::NodeType?,
    ) : Nil
      simple_selectors.each do |simple_selector|
        if simple_selector.is_a?(Selectors::AttributeNodeSelector)
          reached = tested.try { |node_type| related(node_type, simple_selector.name) }
          check_operands(simple_selector.simple_selectors, reached)
        elsif simple_selector.is_a?(Selectors::AttributeSelector) && simple_selector.computed?
          simple_selector.expected.try { |operand| check_operand(simple_selector, operand, tested) }
        elsif simple_selector.is_a?(Selectors::ComputedIdSelector)
          check_name(simple_selector, tested)
        end
      end
    end

    private def check_operand(
      simple_selector : Selectors::AttributeSelector,
      operand : Syntax::Value,
      tested : Schemas::NodeType?,
    ) : Nil
      Functions.check(Declarations::Value.of(operand), operand_checking(tested))
      return unless self_comparing?(simple_selector, operand)

      warn(SelfComparingOperandError.new(operand.position, simple_selector.to_s, simple_selector.name))
    end

    private def check_name(simple_selector : Selectors::ComputedIdSelector, tested : Schemas::NodeType?) : Nil
      value = Declarations::Value.of(simple_selector.value)
      checking = operand_checking(tested)
      Functions.check(value, checking)
      given = value.given(checking) || return
      return if (given.shape.value? || given.shape.entry?) && given.node.nil?

      raise Attributes::TypeMismatchError.new(
        simple_selector.value.position,
        Selectors::ComputedIdSelector::TEXT,
        [Schemas::Schema::TYPE_STRING],
        given.shown,
      )
    end

    private def self_comparing?(simple_selector : Selectors::AttributeSelector, operand : Syntax::Value) : Bool
      return false unless operand.text == Functions::Attr::NAME && operand.from.empty? && operand.args.size == 1

      operand.args.first.text.naming.same?(simple_selector.name)
    end

    private def operand_checking(tested : Schemas::NodeType?) : Functions::Checking
      source = read_source || return Functions::Checking.new(
        tested, self,
        current: @current, testing: true, selecting: @selecting, item: @item, target_side: @target_side,
        content: @content,
      )

      Functions::Checking.new(
        nil, source_checker(source),
        read_tree: Trees::TreeName::Source.new, item: @item, content: @content,
      )
    end

    private def source_checker(source : Schemas::Schema) : SelectorChecker
      SelectorChecker.new(source).tap { |checker| checker.custom_attributes = custom_attributes }
    end

    private def check_items(selector : Syntax::Selector, at : Int32) : Nil
      compound = selector.compounds[at]
      compound.simple_selectors.each do |simple_selector|
        tested = simple_selector.as?(Selectors::ItemsSelector) || next
        list = Declarations::Value.of(tested.list)
        checking = operand_checking(node_type_of(selector, at))
        Functions.check(list, checking)

        outer = @item
        @item = list.given(checking).try(&.item) || Functions::Given.either
        rest = compound.simple_selectors.reject(Selectors::ItemsSelector) + tested.simple_selectors
        compounds = selector.compounds.dup
        compounds[at] = compound.copy_with(simple_selectors: rest)
        check_selector(selector.copy_with(compounds: compounds), current: @current, selecting: @selecting)
        @item = outer
      end
    end

    private def check_counted_values(selector : Syntax::Selector, at : Int32) : Nil
      compound = selector.compounds[at]
      node_type = node_type_of(selector, at)
      parts = compound.simple_selectors.compact_map(&.as?(Selectors::HasSelector)).flat_map do |has|
        has.selectors.compact_map do |path|
          path.compounds.first.pseudo_node if path.compounds.first.simple_selectors.empty?
        end
      end
      compound.pseudo_node.try { |part| parts << part } unless at == 0 && compound.simple_selectors.empty?
      parts.each do |part|
        schema = read_source || (@schema unless node_type)
        next counted_error(node_type, part).try { |error| raise error } unless schema

        schema.node_types.each_value do |each_type|
          counted_error(each_type, part, " on #{each_type.keyword}").try { |error| warn(error) }
        end
      end
    end

    private def counted_error(
      node_type : Schemas::NodeType?,
      part : Syntax::PseudoNode,
      on : String = "",
    ) : Ctt::Error?
      counted = part.simple_selectors.find { |simple| simple.as?(Selectors::PositionSelector).try(&.of) } || return nil
      attribute = node_type.try(&.attribute_named(part.name)) || return nil
      held, list = attribute.shown_value_alone || return nil

      SelectorOnValueError.new(counted.position, part.name, held + on, list)
    end

    private def check_paths(selector : Syntax::Selector, at : Int32) : Nil
      check_paths(selector.compounds[at]) { node_type_of(selector, at) }
    end

    private def check_paths(compound : Syntax::Compound, & : -> Schemas::NodeType?) : Nil
      compound.simple_selectors.each do |simple_selector|
        if simple_selector.is_a?(Selectors::LogicalSelector)
          refuse_misread(simple_selector)
          next check_target_paths(simple_selector, compound) if simple_selector.target?
        end
        paths, ending = case simple_selector
                        when Selectors::LogicalSelector  then {simple_selector.selectors, simple_selector.paths?}
                        when Selectors::PositionSelector then {simple_selector.of || next, true}
                        else                                  next
                        end

        checker = read_source.try { |source| source_checker(source) } || self
        checker.allowed = allowed
        start = yield if simple_selector.is_a?(Selectors::HasSelector) && !read_source
        paths.each do |path|
          checker.check_selector(
            ending ? ending_on(path, compound) : path,
            start,
            current: @current,
            selecting: @selecting,
          )
        end
        @warnings.concat(checker.warnings - @warnings) unless checker.same?(self)
      end
    end

    private def refuse_misread(logical : Selectors::LogicalSelector) : Nil
      written = ":#{logical.plain_name}()"
      if logical.sourced? && !read_source
        raise TargetOnlySelectorError.new(logical.position, ":#{logical.name}()", written)
      end
      return unless logical.target? && logical.is_a?(Selectors::HasSelector)

      sourced = ":#{Selectors::LogicalSelector::SOURCE_PREFIX}#{logical.name}()"
      raise SourceOnlyHasError.new(logical.position, written, sourced)
    end

    private def check_target_paths(target : Selectors::LogicalSelector, compound : Syntax::Compound) : Nil
      target.selectors.each do |path|
        check_target_reads(path)
        check_selector(ending_on(path, compound, own: true), current: @current, selecting: @selecting)
      end
    end

    private def ending_on(
      path : Syntax::Selector, node : Syntax::Compound,
      own : Bool = false,
    ) : Syntax::Selector
      last = path.compounds.last
      return path if last.root? || SelectorChecker.node_type_of(last) != ANY_NODE_TYPE

      name = node_type_name(node, own)
      unless name
        read_source.try { |source| check_on_source(source, last.simple_selectors) } unless own

        return path
      end

      typed = last.copy_with(simple_selectors: [TypeSelector.new(name, last.position)] + last.simple_selectors)

      Syntax::Selector.new(path.compounds[0...-1] + [typed], path.text)
    end

    private def node_type_name(compound : Syntax::Compound, own : Bool) : String?
      if own || !read_source
        name = SelectorChecker.node_type_of(compound)

        return name == ANY_NODE_TYPE || compound.root? ? nil : name
      end

      compound.simple_selectors.compact_map(&.source_type_name).first?
    end

    private def check_cross(selector : Syntax::Selector, at : Int32, scope : Schemas::NodeType?) : Nil
      cross = selector.compounds[at].combinator.as?(Syntax::Cross) || return
      owner_compound = selector.compounds[at - 1]
      part = owner_compound.pseudo_node || return
      own_attribute = at == 1 && part.position == owner_compound.position
      named = own_attribute && scope ? scope : node_type_of(selector, at - 1)
      @schema.node_types_for(named).each do |owner|
        attribute = owner.attribute_named(part.name) || next
        next if attribute.attribute_type.ref?

        on = named ? "" : " on #{owner.keyword}"
        error = NothingToCrossError.new(cross.position, part.name, attribute.shown_held + on)
        raise error if named

        warn(error)
      end
    end

    private def check_step(selector : Syntax::Selector, at : Int32) : Nil
      part = selector.compounds[at].pseudo_node || return
      node_type = node_type_of(selector, at)
      at_name = after(part.position, PSEUDO_NODE_MARKER.size)
      node_type.try(&.check_name(part.name, at_name))
      check_kept(part, node_type)
      families = families(selector.compounds[at])
      members = members_of(families) unless node_type
      if members
        members_holding(families, members, part.name, at_name) { |member| step?(@schema, member, part.name) }
        return
      end
      return if @schema.node_types_for(node_type).any? { |candidate| step?(@schema, candidate, part.name) }
      raise AnyNodeTypeAttributeError.new(at_name, part.name, @schema.attribute_names) unless node_type

      raise Attributes::UnknownAttributeError.new(at_name, node_type.keyword, part.name, node_type.attribute_names)
    end

    def check_kept(rule : Syntax::Rule, place : Syntax::ContentPlace) : Nil
      part = place.kept || return
      rule.selectors.each { |selector| check_kept(part, node_type_of(selector)) }
    end

    private def check_kept(part : Syntax::PseudoNode, node_type : Schemas::NodeType?) : Nil
      kept = part.simple_selectors
      return if kept.empty?
      if read_source
        check_node_types(kept)
        targeted = kept.map do |simple_selector|
          logical = simple_selector.as?(Selectors::LogicalSelector)
          logical && !logical.sourced? ? logical.targeted : simple_selector
        end
        check_paths(Syntax::Compound.new(targeted, part.position)) { nil }

        return check_attributes(Syntax::Compound.new(kept, part.position))
      end

      held = node_type.try { |owner| related(owner, part.name) } || return
      check_node_types(kept)
      check_attributes(@schema, held, kept)
    end

    private def after(position : Position, size : Int32) : Position
      position.copy_with(column: position.column + size)
    end

    private def step?(schema : Schemas::Schema, node_type : Schemas::NodeType, name : String) : Bool
      return true if node_type.attribute_key(name)

      !schema.parent(node_type, name).nil?
    end

    private def check_attributes(compound : Syntax::Compound) : Nil
      read_source.try do |source|
        typed = compound.simple_selectors.compact_map(&.source_type_name).first?
        typed.try do |name|
          return check_attributes(source, source.node_type(name) || return, compound.simple_selectors)
        end
        sourced = families(compound, Selectors::SourceFamilySelector)
        members_of(sourced, source).try { |members| return check_members(source, compound, sourced, members) }

        return check_on_source(source, compound.simple_selectors)
      end
      return check_attributes(@schema, @schema.root, compound.simple_selectors) if SelectorChecker.root?(compound)

      named = SelectorChecker.node_type_of(compound)
      if named != ANY_NODE_TYPE
        return check_attributes(@schema, @schema.node_type(named) || return, compound.simple_selectors)
      end
      families = families(compound)
      members_of(families).try { |members| return check_members(@schema, compound, families, members) }

      warn_on_values(@schema, compound.simple_selectors)
    end

    private def check_members(
      schema : Schemas::Schema, compound : Syntax::Compound,
      families : Array(Selectors::MemberSelector), members : Array(Schemas::NodeType),
    ) : Nil
      compound.simple_selectors.each do |simple_selector|
        at = after(simple_selector.position, marker_size(simple_selector))
        holding = members_holding(families, members, simple_selector.name, at) do |member|
          readable?(schema, member, simple_selector)
        end
        holding.each { |member| check_attributes(schema, member, [simple_selector]) }
      end
    end

    private def warn_on_values(schema : Schemas::Schema, simple_selectors : Array(Selectors::SimpleSelector)) : Nil
      simple_selectors.each do |simple_selector|
        refuse_unquoted(schema, simple_selector)
        schema.node_types.each_value do |node_type|
          warn(value_error(node_type, simple_selector, " on #{node_type.keyword}") || next)
        end
      end
    end

    private def refuse_unquoted(schema : Schemas::Schema, simple_selector : Selectors::SimpleSelector) : Nil
      return unless simple_selector.is_a?(Selectors::AttributeSelector)

      operand = simple_selector.expected || return
      return unless operand.kind.name?
      name = simple_selector.name
      return if schema.node_types.each_value.any? { |node_type| node_type.attribute_named(name).try(&.holds_names?) }

      raise Declarations::UnquotedTextError.new(operand.position, operand.text)
    end

    def warn(error : Ctt::Error) : Nil
      return if allowed.includes?(error.diagnostic.code)

      warning = error.diagnostic.copy_with(severity: Diagnostics::Diagnostic::SEVERITY_WARNING)
      @warnings << warning unless @warnings.includes?(warning)
    end

    private def check_attributes(
      schema : Schemas::Schema,
      node_type : Schemas::NodeType,
      simple_selectors : Array(Selectors::SimpleSelector),
    ) : Nil
      simple_selectors.each do |simple_selector|
        if simple_selector.is_a?(Selectors::AttributeReader)
          node_type.check_name(simple_selector.name, after(simple_selector.position, marker_size(simple_selector)))
        end

        if simple_selector.is_a?(Selectors::AttributeNodeSelector)
          check_held(schema, reached_types(node_type, simple_selector.name), simple_selector.simple_selectors)
        end

        value_error(node_type, simple_selector).try { |error| raise error }
        next if readable?(schema, node_type, simple_selector)

        raise Attributes::UnknownAttributeError.new(
          after(simple_selector.position, marker_size(simple_selector)),
          node_type.keyword,
          simple_selector.name,
          schema.readable_names(node_type),
        )
      end
    end

    private def check_on_source(source : Schemas::Schema, simple_selectors : Array(Selectors::SimpleSelector)) : Nil
      simple_selectors.each do |simple_selector|
        next unless simple_selector.is_a?(Selectors::AttributeReader)
        id = simple_selector.is_a?(Selectors::AttributeSelector)
        name = simple_selector.name
        next if source.readable?(source.root, name, id: id)
        next if source.node_types.each_value.any? { |node_type| source.readable?(node_type, name, id: id) }

        raise AnyNodeTypeAttributeError.new(
          after(simple_selector.position, MARKER_SIZE),
          simple_selector.name,
          source.attribute_names,
          Trees::TreeName::Source.new,
        )
      end

      warn_on_values(source, simple_selectors)
    end

    private def value_error(
      node_type : Schemas::NodeType, simple_selector : Selectors::ExtensionSelector,
      on : String = "",
    ) : Diagnostics::SheetError?
      attribute = node_type.attribute_named(simple_selector.name) || return nil
      if attribute.relation
        rel = Selectors::RelSelector.new(simple_selector.name, simple_selector.position)

        return held_node_error(node_type, attribute, simple_selector, rel.to_s, on)
      end
      return nil if attribute.extension?

      held, _ = attribute.shown_value_alone || return nil

      ExtensionSelectorError.new(simple_selector.position, simple_selector.name, held + on)
    end

    private def value_error(
      node_type : Schemas::NodeType, simple_selector : Selectors::RelSelector,
      on : String = "",
    ) : Diagnostics::SheetError?
      attribute = node_type.attribute_named(simple_selector.name) || return nil
      return nil if attribute.relation

      name = simple_selector.name
      held, _ = attribute.shown_value || return held_node_error(node_type, attribute, simple_selector, "[#{name}]", on)

      ExtensionSelectorError.new(simple_selector.position, name, held + on)
    end

    private def held_node_error(
      node_type : Schemas::NodeType,
      attribute : Attributes::Attribute,
      simple_selector : Selectors::SimpleSelector,
      selector : String,
      on : String,
    ) : HeldNodeSelectorError
      held = attribute.shown_held + on

      HeldNodeSelectorError.new(simple_selector.position, simple_selector.name, held, selector, node_type.keyword)
    end

    private def value_error(
      node_type : Schemas::NodeType, simple_selector : Selectors::AttributeNodeSelector,
      on : String = "",
    ) : Diagnostics::SheetError?
      attribute = node_type.attribute_named(simple_selector.name) || return nil
      held, list = attribute.shown_value_alone || return nil

      SelectorOnValueError.new(simple_selector.simple_selectors.first.position, simple_selector.name, held + on, list)
    end

    private def value_error(
      node_type : Schemas::NodeType, simple_selector : Selectors::AttributeSelector,
      on : String = "",
    ) : Ctt::Error?
      expected = simple_selector.expected || return nil
      attribute = node_type.attribute_named(simple_selector.name) || return nil
      if expected.kind.name? && !attribute.holds_names?
        return Declarations::UnquotedTextError.new(expected.position, expected.text, on)
      end
      if simple_selector.computed?
        listing = Functions::Listing.new(attribute.item_types, simple_selector.name)
        given = Functions.given(expected, operand_checking(node_type).copy_with(listing: listing))
      end
      if attribute.attribute_type.ref?
        shown = RefMatcherCheck.new(attribute, simple_selector.matcher, expected, given).mismatch || return nil
        held = attribute.shown_held + on

        return MatcherMismatchError.new(
          expected.position,
          simple_selector.name,
          held,
          simple_selector.matcher.text,
          shown,
        )
      end
      return nil unless attribute.holds_values?

      data_type = attribute.data_type || return nil
      check = MatcherCheck.new(attribute, data_type, simple_selector.matcher, expected, given)
      given = given.try(&.node).try(&.naming.article) || check.mismatch || return nil

      MatcherMismatchError.new(
        expected.position,
        simple_selector.name,
        check.held + on,
        simple_selector.matcher.text,
        given,
        check.always?,
      )
    end

    private def value_error(
      node_type : Schemas::NodeType, simple_selector : Selectors::SimpleSelector,
      on : String = "",
    ) : Nil
    end

    private def marker_size(simple_selector : Selectors::SimpleSelector) : Int32
      return MARKER_SIZE unless simple_selector.is_a?(Selectors::RelSelector)

      simple_selector.long? ? ":#{Selectors::RelSelector::NAME}(".size : "..".size
    end

    private def related(node_type : Schemas::NodeType, name : String) : Schemas::NodeType?
      reached = reached_types(node_type, name)

      reached.first if reached.size == 1
    end

    private def reached_types(node_type : Schemas::NodeType, name : String) : Array(Schemas::NodeType)
      attribute = node_type.attribute_named(name) || return [@schema.parent(node_type, name)].compact
      return @schema.node_types(attribute) if attribute.holds_nodes?

      @schema.pointed(attribute)
    end

    private def check_held(
      schema : Schemas::Schema,
      reached : Array(Schemas::NodeType),
      simple_selectors : Array(Selectors::SimpleSelector),
    ) : Nil
      return if reached.empty?
      return check_attributes(schema, reached.first, simple_selectors) if reached.size == 1

      simple_selectors.each do |simple_selector|
        fitting = reached.select { |node_type| readable?(schema, node_type, simple_selector) }
        refuse_unread(schema, reached, simple_selector) if fitting.empty?

        failures = fitting.compact_map { |node_type| failure(schema, node_type, simple_selector) }
        raise failures.first if !failures.empty? && failures.size == fitting.size
      end
    end

    private def readable?(
      schema : Schemas::Schema,
      node_type : Schemas::NodeType,
      simple_selector : Selectors::SimpleSelector,
    ) : Bool
      return true unless simple_selector.is_a?(Selectors::AttributeReader)

      schema.readable?(node_type, simple_selector.name, id: simple_selector.is_a?(Selectors::AttributeSelector))
    end

    private def refuse_unread(
      schema : Schemas::Schema,
      reached : Array(Schemas::NodeType),
      simple_selector : Selectors::SimpleSelector,
    ) : NoReturn
      at = after(simple_selector.position, marker_size(simple_selector))
      names = reached.flat_map { |node_type| schema.readable_names(node_type) }.uniq
      raise AnyNodeTypeAttributeError.new(at, simple_selector.name, names) if reached.size == schema.node_types.size

      raise Attributes::UnknownAttributeError.new(
        at, Ctt::Wording.listed(reached.map(&.keyword), "or"), simple_selector.name, names,
      )
    end

    private def failure(
      schema : Schemas::Schema,
      node_type : Schemas::NodeType,
      simple_selector : Selectors::SimpleSelector,
    ) : Ctt::Error?
      check_attributes(schema, node_type, [simple_selector])
      nil
    rescue error : Ctt::Error
      error
    end

    private def check_node_types(simple_selectors : Array(Selectors::SimpleSelector)) : Nil
      simple_selectors.each do |simple_selector|
        check_node_types(simple_selector.simple_selectors) if simple_selector.is_a?(Selectors::AttributeNodeSelector)
        check_family(simple_selector) if simple_selector.is_a?(Selectors::MemberSelector)
        if simple_selector.is_a?(Selectors::AnySourceSelector) && !read_source
          raise SourceAnyOnSourceError.new(simple_selector.position)
        end
        next unless simple_selector.is_a?(Selectors::TypeSelector)

        if simple_selector.pseudo?
          name = simple_selector.name
          if source = read_source
            next if source.keywords.includes?(name)

            refuse_bare_typo(simple_selector)
            refuse_family_name(simple_selector, source)
            raise Schemas::UnknownNodeTypeError.new(simple_selector.position, name, source.keywords)
          end

          if @node_types.includes?(name)
            raise SourceTypeOnSourceError.new(simple_selector.position, name, simple_selector.to_s)
          end
        end
        next if @node_types.includes?(simple_selector.name)

        refuse_bare_typo(simple_selector) if simple_selector.pseudo?
        refuse_family_name(simple_selector, @schema)
        name = simple_selector.name
        tip = name.naming.inline_tip(@node_types)
        raise Schemas::UnknownNodeTypeError.new(simple_selector.position, name, @node_types, tip: tip)
      end
    end

    private def check_family(family : Selectors::MemberSelector) : Nil
      name = family.name
      schema, other = family.schemas(@schema, read_source)
      unless schema
        return unless @schema.family?(name)

        raise SourceFamilyOnSourceError.new(family.position, family.counterpart.to_s, family.to_s)
      end
      return if schema.family?(name)

      if other.try(&.family?(name))
        raise OtherTreeFamilyError.new(family.position, name, family.kind, family.other_tree, family.counterpart.to_s)
      end
      if schema.node_type(name)
        raise NodeTypeFamilyError.new(family.position, name, family.type_selector.to_s)
      end

      raise UnknownFamilyError.new(family.position, name, schema.families.keys, family.kind)
    end

    private def refuse_family_name(type : Selectors::TypeSelector, schema : Schemas::Schema) : Nil
      name = type.name
      if schema.family?(name)
        raise FamilyTypeSelectorError.new(type.position, name, type.family_selector.to_s)
      end
      return unless type.pseudo? && name == Selectors::FamilySelector::NAME

      raise FamilyPseudoBareError.new(type.position, @schema.families.each_key.first? || name)
    end

    private def refuse_bare_typo(simple_selector : Selectors::TypeSelector) : Nil
      name = simple_selector.name
      return unless Parsing::SubtypeSelectorParser.bare_typo?(name)

      raise Parsing::UnknownPseudoExtensionError.new(
        simple_selector.position,
        ":#{name}",
        Parsing::SubtypeSelectorParser::PSEUDO_EXTENSIONS,
      )
    end
  end
end
