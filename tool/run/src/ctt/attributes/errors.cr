module Ctt::Attributes
  sheet_error AttachedListError < Diagnostics::SheetError, attribute : String, collection : String,
    message: "'#{attribute}' holds what map rules attached; a target rule fills each, not the #{collection}" do
    CODE = Extensions::FillOutsideMapError::CODE
  end

  located_error RequiredMissingError,
    node : Trees::Node,
    attribute : String,
    by_rule : Bool = false,
    place : Int32? = nil,
    mapped : Bool = !place.nil?,
    message: "#{RequiredMissingError.owner(node)} is missing #{RequiredMissingError.missing(attribute, place)}, " \
             "but #{RequiredMissingError.requirer(by_rule, mapped)} requires it",
    hint: RequiredMissingError.next_step(node, attribute) do
    def self.missing(attribute : String, place : Int32?) : String
      place ? "a value at '#{attribute}' #{place}" : "'#{attribute}'"
    end

    def self.requirer(by_rule : Bool, mapped : Bool) : String
      return "this map rule" if mapped

      by_rule ? "this rule" : "the schema"
    end

    def self.owner(node : Trees::Node) : String
      return Schemas::Schema::ROOT_NAME if node.root?

      RequiredMissingError.named(node)
    end

    def self.named(node : Trees::Node) : String
      attachment = node.attachment if node.id.generated? && node.attachment != node.owner.try(&.attachment)
      source = attachment.try(&.anchor)
      source = nil if source.nil? || source.same?(node) || source.root?

      "#{node.node_type.keyword} '#{(source || node).shown_ref_id}'"
    end

    def self.next_step(node : Trees::Node, attribute : String) : Diagnostics::NextStep
      name = node.tree_name
      kind = name.rule_kind
      return Diagnostics::Question.new(kind, "#{Syntax::Selector::ROOT}::#{attribute}", misses: true) if node.root?

      source = name.match_node_of(node)
      if source.nil? || source.root?
        return Diagnostics::Question.new(kind, "#{node.node_type.keyword}::#{attribute}", misses: true)
      end

      Diagnostics::Question.new(kind, "#{source.shown_ref_id}::#{attribute}", id: true, misses: true)
    end
  end

  located_error MissingNodeTypeError, node : Trees::Node, attribute : String, place : Int32? = nil,
    message: "'#{attribute}'#{" #{place}" if place} of #{RequiredMissingError.named(node)} has no node type"

  located_error TooManyValuesError, attribute : String, count : Int32, node : Trees::Node,
    message: "'#{attribute}' takes one value, not #{count}, on #{RequiredMissingError.named(node)}"
end
