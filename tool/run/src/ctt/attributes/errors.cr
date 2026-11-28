module Ctt::Attributes
  located_error RequiredMissingError,
    node : Trees::Node?,
    attribute : String,
    by_rule : Bool = false,
    inspected : Bool = true,
    place : Int32? = nil,
    mapped : Bool = !place.nil?,
    message: "#{RequiredMissingError.owner(node)} is missing #{RequiredMissingError.missing(attribute, place)}, " \
             "but #{RequiredMissingError.requirer(by_rule, mapped)} requires it",
    hint: (RequiredMissingError.next_step(node, attribute) if inspected) do
    def self.missing(attribute : String, place : Int32?) : String
      place ? "a value at '#{attribute}' #{place}" : "'#{attribute}'"
    end

    def self.requirer(by_rule : Bool, mapped : Bool) : String
      return "this map rule" if mapped

      by_rule ? "this rule" : "the schema"
    end

    def self.owner(node : Trees::Node?) : String
      return Schemas::Schema::ROOT_NAME if node.nil? || node.root?

      "#{node.node_type.keyword} '#{node.shown_ref_id}'"
    end

    def self.next_step(node : Trees::Node?, attribute : String) : Diagnostics::NextStep?
      found = node || return nil
      kind = Transforming::Result::RULE_KIND_SOURCE
      return Output::Question.new(kind, "#{Syntax::Selector::ROOT}::#{attribute}", misses: true) if found.root?

      Output::Question.new(kind, "#{found.shown_ref_id}::#{attribute}", id: true, misses: true)
    end
  end

  located_error TooManyValuesError, attribute : String, count : Int32, node : Trees::Node,
    message: "'#{attribute}' takes one value, not #{count}, on #{node.node_type.keyword} '#{node.shown_ref_id}'"
end
