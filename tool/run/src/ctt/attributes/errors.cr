module Ctt::Attributes
  located_error RequiredMissingError,
    node : Trees::Node?,
    attribute : String,
    by_rule : Bool = false,
    inspected : Bool = true,
    message: "#{RequiredMissingError.owner(node)} is missing '#{attribute}', " \
             "but #{by_rule ? "this rule" : "the schema"} requires it",
    hint: (RequiredMissingError.next_step(node, attribute) if inspected) do
    def self.owner(node : Trees::Node?) : String
      node ? "#{node.node_type.keyword} '#{node.shown_ref_id}'" : Schemas::Schema::ROOT_SHOWN
    end

    def self.next_step(node : Trees::Node?, attribute : String) : Diagnostics::NextStep?
      node.try do |found|
        Output::Question.new(
          Transforming::Result::RULE_KIND_SOURCE,
          "#{found.shown_ref_id}::#{attribute}",
          id: true,
          misses: true,
        )
      end
    end
  end

  located_error TooManyValuesError, attribute : String, count : Int32, node : Trees::Node,
    message: "'#{attribute}' takes one value, not #{count}, on #{node.node_type.keyword} '#{node.shown_ref_id}'"
end
