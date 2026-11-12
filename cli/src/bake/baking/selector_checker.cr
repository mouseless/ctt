module Bake::Baking
  # Checks a rule's selectors against the schema: their kinds, and the
  # attributes their filters read.
  class SelectorChecker
    # A compound naming no kind, as `*` writes it.
    ANY_KIND = "*"

    @kinds : Set(String)

    def initialize(@schema : Domain::Schema?)
      @kinds = (@schema.try(&.keywords) || [] of String).to_set
    end

    # A pseudo-element, an attribute as a part, steps to the node it holds;
    # ending a rule's selector, it gives `content`, which isn't built yet.
    # Kinds come from the schema.
    def check(rule : Syntax::Rule) : Nil
      rule.selectors.each do |selector|
        selector.compounds.last.pseudo_node.try do |part|
          raise Diagnostics::NotSupportedError.new(part.position, "::#{part.name}")
        end
        check_kinds(selector)
      end
    end

    # The kind of a selector's node at compound `at`: the one it names, or
    # for `x::a > *`, the kind `a` holds on `x`'s, one or a list's, and for
    # `x::a -> *`, the kind `a` points at.
    def kind_of(selector : Syntax::Selector, at : Int32 = selector.compounds.size - 1) : Domain::NodeType?
      schema = @schema || return nil
      compound = selector.compounds[at]
      name = SelectorChecker.kind_of(compound)
      return schema.kind(name) unless name == ANY_KIND && at > 0

      part = selector.compounds[at - 1].pseudo_node || return nil
      owner = kind_of(selector, at - 1) || return nil
      field = owner.field(part.name) || return nil

      reached(owner, field, compound.combinator).try { |reached| schema.kinds[reached]? }
    end

    # The kind a combinator reaches from `owner`'s `field`: what it holds,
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

    # The kind a compound names: `type`, or `*` for any.
    def self.kind_of(compound : Syntax::Compound) : String
      compound.filters.find(&.is_a?(Selectors::TypeSelector)).try(&.name) || ANY_KIND
    end

    # A selector a call takes, `select(child.marked)`, as a rule's.
    def check_selector(selector : Syntax::Selector) : Nil
      check_kinds(selector)
    end

    # Kinds come from the schema; `*` is any, and needs no filter.
    private def check_kinds(selector : Syntax::Selector) : Nil
      selector.compounds.each_with_index do |compound, at|
        check_kinds(compound.filters)
        check_attributes(compound)
        check_step(selector, at)
      end
    end

    # `x::a`: `a` is an attribute of `x`'s kind or, for a node of any kind,
    # of some kind.
    private def check_step(selector : Syntax::Selector, at : Int32) : Nil
      part = selector.compounds[at].pseudo_node || return
      schema = @schema || return
      kind = kind_of(selector, at)
      kinds = kind ? [kind] : schema.kinds.values
      return if kinds.any?(&.field(part.name))

      known = kinds.flat_map(&.fields).uniq.map { |field| Domain::Naming.kebab(field) }
      raise AnyNodeTypeAttributeError.new(part.position, part.name, known) unless kind

      raise UnknownAttributeError.new(part.position, kind.keyword, part.name, known)
    end

    # `type.entty`, `type[rnk]`: a filter's attribute is the compound's
    # kind's, or the ID, which every node has; one naming no kind skips
    # nodes lacking it.
    private def check_attributes(compound : Syntax::Compound) : Nil
      kind = @schema.try(&.kind(SelectorChecker.kind_of(compound))) || return

      check_attributes(kind, compound.filters)
    end

    # Selectors nested in `.x(...)` or `[x ...]` read the node `x` holds or
    # points at, so they're checked against its kind.
    private def check_attributes(kind : Domain::NodeType, filters : Array(Selectors::SimpleSelector)) : Nil
      filters.each do |filter|
        if filter.is_a?(Selectors::AttributeNodeSelector)
          related(kind, filter.name).try { |reached| check_attributes(reached, filter.filters) }
        end
        next unless filter.is_a?(Selectors::ExtensionSelector | Selectors::AttributeSelector | Selectors::AttributeNodeSelector)
        next if kind.field(filter.name) || parent_kind(kind, filter.name)
        next if filter.is_a?(Selectors::AttributeSelector) && kind.id?(filter.name)

        raise UnknownAttributeError.new(
          filter.position,
          kind.keyword,
          filter.name,
          kind.fields.map { |known| Domain::Naming.kebab(known) },
        )
      end
    end

    # The kind of the node `kind`'s attribute `name` holds or points at, or
    # of its parent, the shadow attribute named after it.
    private def related(kind : Domain::NodeType, name : String) : Domain::NodeType?
      field = kind.field(name) || return parent_kind(kind, name)
      reached = kind.held(field) || kind.references[field]? || return nil

      @schema.try(&.kinds[reached]?)
    end

    # The kind named `name` that holds `kind`'s nodes, its parent's: a
    # shadow attribute, unless `kind` declares that name.
    private def parent_kind(kind : Domain::NodeType, name : String) : Domain::NodeType?
      return nil if kind.field(name)

      @schema.try(&.kinds.values.find do |owner|
        Domain::Naming.key(owner.keyword) == Domain::Naming.key(name) &&
          owner.fields.any? { |field| owner.held(field) == kind.name }
      end)
    end

    private def check_kinds(filters : Array(Selectors::SimpleSelector)) : Nil
      filters.each do |filter|
        check_kinds(filter.filters) if filter.is_a?(Selectors::AttributeNodeSelector)
        next unless filter.is_a?(Selectors::TypeSelector)

        if filter.pseudo? && @kinds.includes?(filter.name)
          raise SourceTypeOnSourceError.new(filter.position, filter.name)
        end

        next if @kinds.includes?(filter.name)

        raise UnknownNodeTypeError.new(filter.position, filter.name, @kinds)
      end
    end
  end
end
