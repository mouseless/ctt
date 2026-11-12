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
        selector.compounds.last.pseudo_element.try do |part|
          raise Diagnostics::NotSupportedError.new(part.position, "::#{part.name}")
        end
        check_kinds(selector)
      end
    end

    # The kind of a selector's node at compound `at`: the one it names, or
    # for `x::a > *`, the kind `a` holds on `x`'s, one or a list's, and for
    # `x::a -> *`, the kind `a` points at.
    def kind_of(selector : Syntax::Selector, at : Int32 = selector.compounds.size - 1) : Domain::Kind?
      schema = @schema || return nil
      compound = selector.compounds[at]
      name = SelectorChecker.kind_of(compound)
      return schema.kind(name) unless name == ANY_KIND && at > 0

      part = selector.compounds[at - 1].pseudo_element || return nil
      owner = kind_of(selector, at - 1) || return nil
      field = owner.field(part.name) || return nil

      reached(owner, field, compound.combinator).try { |reached| schema.kinds[reached]? }
    end

    # The kind a combinator reaches from `owner`'s `field`: what it holds,
    # what it points at, or, with a space, nothing in particular.
    private def reached(owner : Domain::Kind, field : String, combinator : Syntax::Child) : String?
      owner.held(field)
    end

    private def reached(owner : Domain::Kind, field : String, combinator : Syntax::Cross) : String?
      owner.references[field]?
    end

    private def reached(owner : Domain::Kind, field : String, combinator : Syntax::Descendant) : String?
      nil
    end

    # The kind a compound names: `type`, or `*` for any.
    def self.kind_of(compound : Syntax::Compound) : String
      compound.filters.find(&.is_a?(Filters::KindFilter)).try(&.name) || ANY_KIND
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
      part = selector.compounds[at].pseudo_element || return
      schema = @schema || return
      kind = kind_of(selector, at)
      kinds = kind ? [kind] : schema.kinds.values
      return if kinds.any?(&.field(part.name))

      known = kinds.flat_map(&.fields).uniq.map { |field| Domain::Naming.kebab(field) }
      raise AnyKindAttributeError.new(part.position, part.name, known) unless kind

      raise UnknownAttributeError.new(part.position, kind.keyword, part.name, known)
    end

    # `type.entty`, `type[rnk]`: a filter's attribute is the compound's
    # kind's, or the ID, which every node has; one naming no kind skips
    # nodes lacking it.
    private def check_attributes(compound : Syntax::Compound) : Nil
      name = SelectorChecker.kind_of(compound)
      kind = @schema.try(&.kind(name)) || return
      compound.filters.each do |filter|
        next unless filter.is_a?(Filters::MarkFilter) || filter.is_a?(Filters::FieldFilter)
        next if kind.field(filter.name)
        next if filter.is_a?(Filters::FieldFilter) && kind.id?(filter.name)

        raise UnknownAttributeError.new(
          filter.position,
          name,
          filter.name,
          kind.fields.map { |known| Domain::Naming.kebab(known) },
        )
      end
    end

    private def check_kinds(filters : Array(Filters::Filter)) : Nil
      filters.each do |filter|
        check_kinds(filter.filters) if filter.is_a?(Filters::ReferenceFilter)
        next unless filter.is_a?(Filters::KindFilter)

        raise KindFilterOnSourceError.new(filter.position, filter.name) if filter.pseudo? && @kinds.includes?(filter.name)

        next if @kinds.includes?(filter.name)

        raise UnknownKindError.new(filter.position, filter.name, @kinds)
      end
    end
  end
end
