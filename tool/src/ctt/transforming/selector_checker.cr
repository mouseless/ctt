module Ctt::Transforming
  # Checks a rule's selectors against the schema: their node types, and the
  # attributes their selectors read.
  class SelectorChecker
    ANY_NODE_TYPE = "*"

    @node_types : Set(String)
    # Each `.x` or selectors after `x` meeting a value in a compound naming
    # no type, once.
    getter warnings = [] of Diagnostics::Diagnostic

    def initialize(@schema : Domain::Schema?)
      @node_types = (@schema.try(&.keywords) || [] of String).to_set
    end

    # A pseudo-node, an attribute as a part, steps to the node it holds;
    # ending a rule's selector, it gives `content`, which isn't built yet.
    def check(rule : Syntax::Rule) : Nil
      rule.selectors.each do |selector|
        selector.compounds.last.pseudo_node.try do |part|
          raise Diagnostics::NotSupportedError.new(part.position, "::#{part.name}")
        end

        check_selector(selector)
      end
    end

    # The first value the block gives on the node types a rule's selectors
    # name, every one for a selector naming none.
    def given_on(rule : Syntax::Rule, & : Domain::NodeType -> T?) : T? forall T
      schema = @schema || return nil
      rule.selectors.each do |selector|
        schema.node_types_for(named_type_of(selector)).each do |node_type|
          found = yield node_type
          return found unless found.nil?
        end
      end
    end

    # The node type a rule's selector names, the one its declarations go by:
    # a block's, the one its attribute holds; `*` names none, after `::x` too.
    def named_type_of(selector : Syntax::Selector) : Domain::NodeType?
      last = selector.compounds.last
      return node_type_of(selector) if last.simple_selectors.any?(Selectors::ItemSelector)

      @schema.try(&.node_type(SelectorChecker.node_type_of(last)))
    end

    # The node type of a selector's node at compound `at`: the one it names, or
    # for `x::a > *`, the node type `a` holds on `x`'s, one or a list's, and for
    # `x::a -> *`, the node type `a` points at, or `x`'s parent's, `a` naming it.
    def node_type_of(selector : Syntax::Selector, at : Int32 = selector.compounds.size - 1) : Domain::NodeType?
      schema = @schema || return nil
      compound = selector.compounds[at]
      name = SelectorChecker.node_type_of(compound)
      return schema.node_type(name) unless name == ANY_NODE_TYPE && at > 0

      part = selector.compounds[at - 1].pseudo_node || return nil
      owner = node_type_of(selector, at - 1) || return nil
      field = owner.field(part.name)
      return parent(schema, owner, part.name, compound.combinator) unless field

      reached(owner, field, compound.combinator).try { |reached| schema.node_types[reached]? }
    end

    # The node type a combinator reaches from `owner`'s `field`: what it holds,
    # what it points at, or, with a space, nothing in particular.
    private def reached(owner : Domain::NodeType, field : String, combinator : Syntax::Child) : String?
      owner.held(field)
    end

    private def reached(owner : Domain::NodeType, field : String, combinator : Syntax::Cross) : String?
      owner.references[field]?
    end

    private def reached(owner : Domain::NodeType, field : String, combinator : Syntax::Descendant) : String?
      nil
    end

    # `x::a -> *` crosses `x`'s parent when `a` names its node type, as it
    # crosses a ref; no other combinator steps up.
    private def parent(
      schema : Domain::Schema,
      owner : Domain::NodeType,
      name : String,
      combinator : Syntax::Cross,
    ) : Domain::NodeType?
      schema.parent(owner, name)
    end

    private def parent(
      schema : Domain::Schema,
      owner : Domain::NodeType,
      name : String,
      combinator : Syntax::Child | Syntax::Descendant,
    ) : Domain::NodeType?
      nil
    end

    def gives_values?(selector : Syntax::Selector) : Bool
      return true if selector.compounds.last.pseudo_node

      ends_on_item_of_values?(selector)
    end

    private def ends_on_item_of_values?(selector : Syntax::Selector) : Bool
      at = selector.compounds.size - 2
      return false if at < 0

      part = selector.compounds[at].pseudo_node || return false
      schema = @schema || return false

      schema.node_types_for(node_type_of(selector, at)).any? do |owner|
        owner.field(part.name).try { |field| owner.holds_values?(field) } || false
      end
    end

    def self.node_type_of(compound : Syntax::Compound) : String
      compound.find(Selectors::TypeSelector).try(&.name) || ANY_NODE_TYPE
    end

    # A selector's node types, attributes and `::` steps; a call's too,
    # `select(child.marked)`, as a rule's.
    def check_selector(selector : Syntax::Selector) : Nil
      selector.compounds.each_with_index do |compound, at|
        check_node_types(compound.simple_selectors)
        check_attributes(compound)
        check_step(selector, at)
      end
    end

    # `x::a`: `a` is an attribute of `x`'s node type or, for a node of any type,
    # of some node type.
    private def check_step(selector : Syntax::Selector, at : Int32) : Nil
      part = selector.compounds[at].pseudo_node || return
      schema = @schema || return
      node_type = node_type_of(selector, at)
      crossed = selector.compounds[at + 1]?.try(&.combinator)
      return if schema.node_types_for(node_type).any? { |candidate| step?(schema, candidate, part.name, crossed) }
      raise AnyNodeTypeAttributeError.new(part.position, part.name, schema.attribute_names) unless node_type

      raise UnknownAttributeError.new(part.position, node_type.keyword, part.name, node_type.attribute_names)
    end

    # `x::a`, `a` an attribute of `x`'s node type, or its parent's.
    private def step?(
      schema : Domain::Schema,
      node_type : Domain::NodeType,
      name : String,
      crossed : Syntax::Combinator?,
    ) : Bool
      return true if node_type.field(name)
      return false unless crossed

      !schema.parent(node_type, name).nil?
    end

    # `class.entty`, `class[rnk]`: a selector's attribute is the compound's
    # node type's, or the ID, which every node has; one naming no node type
    # skips nodes lacking it, and warns on each node type where it meets a
    # value, which it skips too.
    private def check_attributes(compound : Syntax::Compound) : Nil
      schema = @schema || return
      named = SelectorChecker.node_type_of(compound)
      if named != ANY_NODE_TYPE
        return check_attributes(schema, schema.node_type(named) || return, compound.simple_selectors)
      end

      compound.simple_selectors.each do |simple_selector|
        schema.node_types.each_value do |node_type|
          error = value_error(node_type, simple_selector, " on #{node_type.keyword}") || next
          warning = error.diagnostic.copy_with(severity: Diagnostics::Diagnostic::WARNING)
          @warnings << warning unless @warnings.includes?(warning)
        end
      end
    end

    # Selectors nested in `.x(...)` or `[x ...]` read the node `x` holds or
    # points at, so they're checked against its node type.
    private def check_attributes(
      schema : Domain::Schema,
      node_type : Domain::NodeType,
      simple_selectors : Array(Selectors::SimpleSelector),
    ) : Nil
      simple_selectors.each do |simple_selector|
        if simple_selector.is_a?(Selectors::AttributeNodeSelector)
          related(node_type, simple_selector.name).try do |reached|
            check_attributes(schema, reached, simple_selector.simple_selectors)
          end
        end

        value_error(node_type, simple_selector).try { |error| raise error }
        next unless simple_selector.is_a?(Selectors::AttributeReader)
        id = simple_selector.is_a?(Selectors::AttributeSelector)
        next if schema.readable?(node_type, simple_selector.name, id: id)

        raise UnknownAttributeError.new(
          simple_selector.position,
          node_type.keyword,
          simple_selector.name,
          schema.readable_names(node_type),
        )
      end
    end

    # `.x` on primitive data, or selectors after `x` on any value; `on` names
    # the node type, in a warning.
    private def value_error(
      node_type : Domain::NodeType,
      simple_selector : Selectors::ExtensionSelector,
      on : String = "",
    ) : Diagnostics::SheetError?
      field = node_type.field(simple_selector.name) || return nil
      return nil if node_type.extension?(field)

      held, _ = node_type.value(field) || return nil
      ExtensionSelectorError.new(simple_selector.position, simple_selector.name, held + on)
    end

    private def value_error(
      node_type : Domain::NodeType,
      simple_selector : Selectors::AttributeNodeSelector,
      on : String = "",
    ) : Diagnostics::SheetError?
      field = node_type.field(simple_selector.name) || return nil
      held, list = node_type.value(field) || return nil

      SelectorOnValueError.new(simple_selector.simple_selectors.first.position, simple_selector.name, held + on, list)
    end

    # Any other selector reads no attribute's value.
    private def value_error(
      node_type : Domain::NodeType,
      simple_selector : Selectors::SimpleSelector,
      on : String = "",
    ) : Nil
    end

    # The node type of the node `node_type`'s attribute `name` holds or points at, or
    # of its parent, the shadow attribute named after it.
    private def related(node_type : Domain::NodeType, name : String) : Domain::NodeType?
      field = node_type.field(name) || return @schema.try(&.parent(node_type, name))
      reached = node_type.held(field) || node_type.references[field]? || return nil

      @schema.try(&.node_types[reached]?)
    end

    private def check_node_types(simple_selectors : Array(Selectors::SimpleSelector)) : Nil
      simple_selectors.each do |simple_selector|
        check_node_types(simple_selector.simple_selectors) if simple_selector.is_a?(Selectors::AttributeNodeSelector)
        next unless simple_selector.is_a?(Selectors::TypeSelector)

        if simple_selector.pseudo? && @node_types.includes?(simple_selector.name)
          raise SourceTypeOnSourceError.new(simple_selector.position, simple_selector.name)
        end
        next if @node_types.includes?(simple_selector.name)

        raise UnknownNodeTypeError.new(simple_selector.position, simple_selector.name, @node_types)
      end
    end
  end
end
