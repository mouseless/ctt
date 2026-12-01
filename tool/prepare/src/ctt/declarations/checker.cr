module Ctt::Declarations
  abstract struct Checker
    getter rule : Syntax::Rule
    getter declaration : Syntax::Declaration
    getter selectors : Selectors::SelectorChecker
    getter reads : Selectors::SelectorChecker
    getter values : Array(Value)

    def initialize(
      @rule : Syntax::Rule, @declaration : Syntax::Declaration, @selectors : Selectors::SelectorChecker,
      reads : Selectors::SelectorChecker? = nil,
    )
      @reads = reads || @selectors
      @values = @declaration.values.map { |value| Value.of(value) }
    end

    def value : Value
      values.first
    end

    def calls(node_type : Schemas::NodeType?, place : Syntax::ContentPlace? = nil) : Functions::Checking
      return Functions::Checking.new(node_type, selectors, place) if reads.same?(selectors)

      Functions::Checking.new(source_type, reads, place, Trees::TreeName::Source.new, attached_source)
    end

    private def attached_source : Functions::Given?
      owners = rule.selectors.map { |selector| selectors.node_type_of(selector).try(&.keyword) }
      owner = owners.first? || return nil
      return nil unless owners.all?(&.==(owner))

      sources = selectors.attached_sources
      place = declaration.place
      return sources.of_node_type(owner) unless place && attached?(place)

      key = selectors.schema.node_type(owner).try(&.attribute_named(place.attribute)).try(&.key) || return nil
      sources.of_attribute(owner, key)
    end

    private def source_type : Schemas::NodeType?
      place = declaration.place
      return attached_type(place) if place && attached?(place)

      names = rule.selectors.map do |selector|
        selector.compounds.last.simple_selectors.find do |simple|
          simple.is_a?(Selectors::TypeSelector) && simple.pseudo?
        end.try(&.name)
      end
      name = names.first? || return nil
      return nil unless names.all?(&.==(name))

      reads.schema.node_type(name)
    end

    private def attached?(place : Syntax::ContentPlace) : Bool
      owner = selectors.node_type_of(rule.selectors.first) || return true
      held = owner.attribute_named(place.attribute) || return true

      !(held.collection.single? && held.holds_values?)
    end

    private def attached_type(place : Syntax::ContentPlace) : Schemas::NodeType?
      kept = place.kept || return nil
      type = kept.simple_selectors.find { |simple| simple.is_a?(Selectors::TypeSelector) && simple.pseudo? }

      type.try { |found| reads.schema.node_type(found.as(Selectors::TypeSelector).name) }
    end
  end
end
