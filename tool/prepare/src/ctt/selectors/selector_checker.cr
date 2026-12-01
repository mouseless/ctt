module Ctt::Selectors
  class SelectorChecker
    PSEUDO_NODE_MARKER = "::"
    MARKER_SIZE        = 1

    ANY_NODE_TYPE = "*"

    def self.node_type_of(compound : Syntax::Compound) : String
      compound.find(Selectors::TypeSelector).try(&.name) || ANY_NODE_TYPE
    end

    def self.root?(compound : Syntax::Compound) : Bool
      compound.root? && node_type_of(compound) == ANY_NODE_TYPE
    end

    @node_types : Set(String)

    getter schema : Schemas::Schema
    property custom_attributes = Attributes::CustomAttributes.new
    property read_source : Schemas::Schema? = nil
    getter warnings = [] of Diagnostics::Diagnostic
    getter attached_sources = Functions::AttachedSources.new

    def initialize(@schema : Schemas::Schema)
      @node_types = @schema.keywords.to_set
    end

    def check(rule : Syntax::Rule) : Nil
      rule.selectors.each do |selector|
        hash = selector.compounds[-2]?.try(&.pseudo_node)
        if hash && Functions::Ending.new(selector).value_entries?(self)
          rule.declarations
            .find { |declaration| declaration.property != Syntax::Declaration::CONTENT }
            .try do |declaration|
              place = "#{hash.name} > #{selector.compounds.last}"
              raise PlaceAttributeError.new(declaration.position, place, declaration.property)
            end
        end

        selector.compounds.last.pseudo_node.try do |part|
          rule.declarations
            .find { |declaration| declaration.property != Syntax::Declaration::CONTENT }
            .try do |declaration|
              raise PlaceAttributeError.new(declaration.position, part.name, declaration.property)
            end

          raise Diagnostics::NotSupportedError.new(part.position, "::#{part.name}")
        end

        check_target_reads(selector) if read_source
        check_selector(selector)
      end
    end

    private def check_target_reads(selector : Syntax::Selector) : Nil
      cross = selector.compounds.find(&.combinator.is_a?(Syntax::Cross)).try(&.combinator.as(Syntax::Cross)) || return

      raise SourceOnlySelectorError.new(cross.position, "->")
    end

    def given_on(rule : Syntax::Rule, & : Schemas::NodeType -> T?) : T? forall T
      rule.selectors.each do |selector|
        @schema.node_types_for(named_type_of(selector)).each do |node_type|
          found = yield node_type
          return found unless found.nil?
        end
      end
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

      reached(attribute, compound.combinator).try { |reached| @schema.node_types[reached]? }
    end

    private def reached(attribute : Attributes::Attribute, combinator : Syntax::Child) : String?
      attribute.node_type if attribute.attribute_type.node_type?
    end

    private def reached(attribute : Attributes::Attribute, combinator : Syntax::Cross) : String?
      attribute.node_type if attribute.attribute_type.ref?
    end

    private def reached(attribute : Attributes::Attribute, combinator : Syntax::Descendant) : String?
      nil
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
      combinator : Syntax::Child | Syntax::Descendant,
    ) : Schemas::NodeType?
      nil
    end

    def ends_on_item_of_values?(selector : Syntax::Selector) : Bool
      at = selector.compounds.size - 2
      return false if at < 0

      part = selector.compounds[at].pseudo_node || return false

      @schema.node_types_for(node_type_of(selector, at)).any? do |owner|
        owner.attribute_named(part.name).try(&.holds_values?) || false
      end
    end

    def check_selector(selector : Syntax::Selector, scope : Schemas::NodeType? = nil) : Nil
      selector.compounds.each_with_index do |compound, at|
        check_node_types(compound.simple_selectors)
        check_attributes(compound)
        check_step(selector, at)
        check_cross(selector, at, scope)
      end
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
        typed = compound.simple_selectors.find { |simple| simple.is_a?(Selectors::TypeSelector) && simple.pseudo? }
        typed.try { |type| return check_attributes(source, source.node_type(type.name) || return, compound.simple_selectors) }

        return check_on_source(source, compound.simple_selectors)
      end
      return check_attributes(@schema, @schema.root, compound.simple_selectors) if SelectorChecker.root?(compound)

      named = SelectorChecker.node_type_of(compound)
      if named != ANY_NODE_TYPE
        return check_attributes(@schema, @schema.node_type(named) || return, compound.simple_selectors)
      end

      warn_on_values(@schema, compound.simple_selectors)
    end

    private def warn_on_values(schema : Schemas::Schema, simple_selectors : Array(Selectors::SimpleSelector)) : Nil
      simple_selectors.each do |simple_selector|
        schema.node_types.each_value do |node_type|
          warn(value_error(node_type, simple_selector, " on #{node_type.keyword}") || next)
        end
      end
    end

    private def warn(error : Ctt::Error) : Nil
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
          node_type.check_name(simple_selector.name, after(simple_selector.position, MARKER_SIZE))
        end

        if simple_selector.is_a?(Selectors::AttributeNodeSelector)
          related(node_type, simple_selector.name).try do |reached|
            check_attributes(schema, reached, simple_selector.simple_selectors)
          end
        end

        value_error(node_type, simple_selector).try { |error| raise error }
        next unless simple_selector.is_a?(Selectors::AttributeReader)
        id = simple_selector.is_a?(Selectors::AttributeSelector)
        next if schema.readable?(node_type, simple_selector.name, id: id)

        raise Attributes::UnknownAttributeError.new(
          after(simple_selector.position, MARKER_SIZE),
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
      return nil if attribute.extension?

      held, _ = attribute.shown_value || return nil
      ExtensionSelectorError.new(simple_selector.position, simple_selector.name, held + on)
    end

    private def value_error(
      node_type : Schemas::NodeType, simple_selector : Selectors::AttributeNodeSelector,
      on : String = "",
    ) : Diagnostics::SheetError?
      attribute = node_type.attribute_named(simple_selector.name) || return nil
      held, list = attribute.shown_value || return nil

      SelectorOnValueError.new(simple_selector.simple_selectors.first.position, simple_selector.name, held + on, list)
    end

    private def value_error(
      node_type : Schemas::NodeType, simple_selector : Selectors::AttributeSelector,
      on : String = "",
    ) : Ctt::Error?
      expected = simple_selector.expected || return nil
      attribute = node_type.attribute_named(simple_selector.name) || return nil
      return nil unless attribute.holds_values?

      data_type = attribute.data_type || return nil
      check = MatcherCheck.new(attribute, data_type, simple_selector.matcher, expected)
      given = check.mismatch || return nil

      MatcherMismatchError.new(expected.position, simple_selector.name, check.held + on, simple_selector.matcher.text, given)
    end

    private def value_error(
      node_type : Schemas::NodeType, simple_selector : Selectors::SimpleSelector,
      on : String = "",
    ) : Nil
    end

    private def related(node_type : Schemas::NodeType, name : String) : Schemas::NodeType?
      attribute = node_type.attribute_named(name) || return @schema.parent(node_type, name)
      reached = attribute.node_type || return nil

      @schema.node_types[reached]?
    end

    private def check_node_types(simple_selectors : Array(Selectors::SimpleSelector)) : Nil
      simple_selectors.each do |simple_selector|
        check_node_types(simple_selector.simple_selectors) if simple_selector.is_a?(Selectors::AttributeNodeSelector)
        next unless simple_selector.is_a?(Selectors::TypeSelector)

        if simple_selector.pseudo?
          name = simple_selector.name
          if source = read_source
            next if source.keywords.includes?(name)

            raise Schemas::UnknownNodeTypeError.new(simple_selector.position, name, source.keywords)
          end
          raise SourceTypeOnSourceError.new(simple_selector.position, name, simple_selector.to_s) if @node_types.includes?(name)
        end
        next if @node_types.includes?(simple_selector.name)

        raise Schemas::UnknownNodeTypeError.new(simple_selector.position, simple_selector.name, @node_types)
      end
    end
  end
end
