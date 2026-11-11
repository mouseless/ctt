module Bake::Baking
  # Checks a rule's selectors against the schema: their kinds, and the
  # attributes their filters read.
  class SelectorChecker
    # How messages name a node of no particular kind.
    ANY_KIND = "member"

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

    # The kind a compound names, as messages say it: `type`, or `member`.
    def self.kind_of(compound : Syntax::Compound) : String
      compound.filters.find(&.is_a?(Filters::KindFilter)).try(&.name) || ANY_KIND
    end

    # Kinds come from the schema; `*` is any, and needs no filter.
    private def check_kinds(selector : Syntax::Selector) : Nil
      selector.compounds.each do |compound|
        check_kinds(compound.filters)
        check_attributes(compound)
      end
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
        next if filter.is_a?(Filters::FieldFilter) && filter.name == Domain::Node::ID_ATTRIBUTE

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
        raise KindPseudoError.new(filter.position, filter.name) if filter.pseudo? && @kinds.includes?(filter.name)
        next if @kinds.includes?(filter.name)

        raise UnknownKindError.new(filter.position, filter.name, @kinds)
      end
    end
  end
end
