require "../diagnostics/errors"

module Ctt::Attributes
  include ErrorMacros

  located_error TypeMismatchError, attribute : String, types : Array(String), given : String,
    message: "'#{attribute}' takes #{TypeMismatchError.named(types)}, not #{given}" do
    HASH_ENTRIES = "hash entries"

    def self.named(types : Array(String)) : String
      (types - [Schemas::Schema::TYPE_NULL]).map { |type| named(type) }.join(" or ")
    end

    def self.named(type : String) : String
      type == Schemas::Schema::TYPE_HASH ? HASH_ENTRIES : type.naming.article
    end
  end

  located_error NoEmptyValueError < TypeMismatchError, attribute : String, type : String,
    message: "'#{attribute}' is #{type.naming.article} and has no empty value"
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
  sheet_error UnknownAttributeError, node_type : String, attribute : String, attributes : Enumerable(String),
    message: "#{node_type} has no attribute '#{attribute}'#{attribute.naming.hint(attributes)}"
end
