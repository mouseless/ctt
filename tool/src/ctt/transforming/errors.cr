require "../diagnostics/errors"
require "../domain/errors"

module Ctt::Transforming
  include ErrorMacros

  # Given by a rule or read from a tree; a base, so first.
  located_error TypeMismatchError, field : String, types : Array(String), given : String,
    message: "'#{field}' takes #{TypeMismatchError.named(types)}, not #{given}" do
    # The types as a message names them, but the `null` making one optional.
    def self.named(types : Array(String)) : String
      (types - [Domain::Schema::NULL_TYPE]).map { |type| Domain::Naming.article(type) }.join(" or ")
    end
  end

  # The base of every error with this code, so first.
  abstract class CallFailedError < Diagnostics::SheetError
    CODE = "call-failed"
  end

  # `*::x`, an attribute no node type has.
  sheet_error AnyNodeTypeAttributeError < Diagnostics::SheetError, attribute : String, attributes : Enumerable(String),
    message: "no node type has an attribute '#{attribute}'#{Diagnostics::Hint.for(attribute, attributes)}" do
    CODE = UnknownAttributeError::CODE
  end

  # Two child nodes of one node with one ID: in a list, or across its
  # attributes, `holder` holding the first.
  located_error DuplicateIdError, field : String, id : String, holder : String? = nil,
    message: DuplicateIdError.problem(field, id, holder) do
    def self.problem(field : String, id : String, holder : String?) : String
      return "'#{field}' already has an item '#{id}'" unless holder

      "'#{field}' can't hold '#{id}', which '#{holder}' holds"
    end
  end

  # A value alone on a hash, which takes entries, a key and its value.
  located_error EntriesExpectedError < TypeMismatchError, field : String, given : String,
    message: "'#{field}' takes hash entries, not #{given}"
  # `.x` on primitive data, `held` saying what, and on which node type in a
  # warning: "a number on method".
  sheet_error ExtensionSelectorError, name : String, held : String,
    message: "'#{name}' is #{held}; '[#{name}]' tests its value"

  # A key on a node type declaring no ID, from a rule or a tree.
  located_error GeneratedIdError, node_type : String, key : String,
    message: "#{node_type} declares no ID, so it can't take the key '#{key}'"
  sheet_error IdEditedError, attribute : String, message: "'#{attribute}' is the node's ID and can't be given"
  sheet_error LayerOnBothAxesError, name : String, axis : String,
    message: "'#{name}' is already a #{axis}; a layer is a tier or a level, not both"
  # `empty` on a type with no empty value: a boolean, an enum, a union, a single ref.
  located_error NoEmptyValueError < TypeMismatchError, field : String, type : String,
    message: "'#{field}' is #{Domain::Naming.article(type)} and has no empty value"
  sheet_error NoHitError, selectors : String, message: "'#{selectors}' hits no node",
    hint: Output::Question.new(Result::SOURCE, position.to_s, misses: true)
  sheet_error NoRuleError, message: "no rule starts here"
  located_error NotBuiltTargetError < Domain::UnbuiltError, target : String,
    message: "'inspect #{target}' is not supported yet"
  # On a node, or on the root, which isn't one: `node` is nil. `by_rule`:
  # an `auto` asked for it, not the schema.
  located_error RequiredMissingError, node : Domain::Node?, attribute : String, by_rule : Bool = false,
    message: "#{RequiredMissingError.owner(node)} is missing '#{attribute}', " \
             "but #{by_rule ? "this rule" : "the schema"} requires it",
    hint: RequiredMissingError.next_step(node, attribute) do
    def self.owner(node : Domain::Node?) : String
      node ? "#{node.node_type.keyword} '#{node.shown_ref_id}'" : Domain::Schema::ROOT_SHOWN
    end

    def self.next_step(node : Domain::Node?, attribute : String) : Diagnostics::NextStep?
      node.try do |found|
        Output::Question.new(Result::SOURCE, "#{found.shown_ref_id}::#{attribute}", id: true, misses: true)
      end
    end
  end

  abstract class InvalidOrderError < Diagnostics::SheetError
    CODE = "invalid-order"
  end

  # `!main derived`, `!override infra`: an order's second tier or level.
  sheet_error SecondLayerError < InvalidOrderError, axis : String, name : String,
    message: "one #{axis} is enough; '#{name}' is the second"
  # Subtype selectors after an attribute holding a value, at the first;
  # `held` as for `ExtensionSelectorError`.
  sheet_error SelectorOnValueError, name : String, held : String, list : Bool,
    message: "'#{name}' is #{held}, not #{list ? "nodes" : "a node"}; selectors after it test nothing"
  sheet_error SourceTypeOnSourceError, node_type : String,
    message: "write the type as a type selector, '#{node_type}', not ':#{node_type}'"
  # A single ref given several nodes, at the value.
  located_error TooManyNodesError, field : String, node_type : String, nodes : Array(Domain::Node),
    message: "'#{field}' takes one #{node_type}, not #{nodes.size}: " \
             "#{nodes.join(", ") { |node| "'#{node.shown_ref_id}'" }}"
  # `!override derived`
  sheet_error TierAfterLevelError < InvalidOrderError, message: "the tier goes before the level"
  # Several values where one is expected, at the first.
  located_error TooManyValuesError, field : String, count : Int32, node : Domain::Node,
    message: "'#{field}' takes one value, not #{count}, on #{node.node_type.keyword} '#{node.shown_ref_id}'"
  sheet_error UnknownAttributeError, node_type : String, attribute : String, attributes : Enumerable(String),
    message: "#{node_type} has no attribute '#{attribute}'#{Diagnostics::Hint.for(attribute, attributes)}"
  sheet_error UnknownLayerError < Diagnostics::UnknownNameError, name : String, names : Enumerable(String),
    message: "unknown tier or level '#{name}'#{Diagnostics::Hint.for(name, names)}"
  sheet_error UnknownNodeTypeError < Diagnostics::UnknownNameError, node_type : String, node_types : Enumerable(String),
    message: Diagnostics::Hint.unknown_node_type(node_type, node_types.to_a)
  sheet_error UnquotedTextError, text : String,
    message: "expected a value, found '#{text}'; quote text, as in \"#{text}\""
  # A ref given a node of a type it doesn't point at, at the value.
  located_error WrongNodeTypeError, field : String, node_type : String, node : Domain::Node,
    message: "'#{field}' takes #{Domain::Naming.article(node_type)}, " \
             "not #{node.node_type.keyword} '#{node.shown_ref_id}'"
end
