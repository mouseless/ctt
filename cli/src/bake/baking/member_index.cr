module Bake::Baking
  # Members bucketed by id, kind and annotation, so a rule is checked only
  # against members that could match it. Annotation buckets follow the run.
  class MemberIndex
    @by_name : Hash(Int32, Array(Domain::Member))
    @by_kind : Hash(Int32, Array(Domain::Member))
    @by_annotation = {} of Int32 => Set(Domain::Member)

    def initialize(@members : Array(Domain::Member))
      @by_name = members.group_by(&.name_id)
      @by_kind = members.group_by(&.kind_id)
      members.each { |member| member.annotations.each { |entry| annotated(member, entry.id) } }
    end

    def annotated(member : Domain::Member, id : Int32) : Nil
      (@by_annotation[id] ||= Set(Domain::Member).new) << member
    end

    # The members with the annotation, in model order.
    def annotated_with(id : Int32) : Array(Domain::Member)
      (@by_annotation[id]?.try(&.to_a) || [] of Domain::Member).sort_by!(&.index)
    end

    def unannotated(member : Domain::Member, id : Int32) : Nil
      @by_annotation[id]?.try(&.delete(member))
    end

    # Each selector of the rule narrows by the most selective part of its last
    # compound (an id, then an annotation, then a kind), or to the members
    # below an owner it names by id, whichever is smaller. In model order, as
    # if every member were checked.
    def candidates(rule : Syntax::Rule) : Array(Domain::Member)
      buckets = rule.selectors.map { |selector| bucket(selector) }
      return @members if buckets.any?(&.nil?)

      buckets.flat_map(&.not_nil!.to_a).uniq.sort_by!(&.index)
    end

    private def bucket(selector : Syntax::Selector) : Enumerable(Domain::Member)?
      best = bucket(selector.compounds.last)
      selector.compounds[0...-1].each do |compound|
        named = compound.filters.find(&.is_a?(Filters::NameFilter)) || next
        below = (@by_name[named.id]? || [] of Domain::Member).flat_map { |owner| owner.self_and_descendants[1..] }
        best = below if best.nil? || below.size < best.size
      end

      best
    end

    private def bucket(compound : Syntax::Compound) : Enumerable(Domain::Member)?
      filters = compound.filters
      if name = filters.find(&.is_a?(Filters::NameFilter))
        return @by_name[name.id]? || [] of Domain::Member
      end

      if marker = filters.find(&.is_a?(Filters::AnnotationFilter))
        return @by_annotation[marker.id]? || [] of Domain::Member
      end

      kind = filters.find { |filter| filter.is_a?(Filters::KindFilter) && filter.id != Filters::KindFilter::ANY_ID }
      kind.try { |filter| @by_kind[filter.id]? || [] of Domain::Member }
    end
  end
end
