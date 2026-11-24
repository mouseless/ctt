require "../diagnostics/errors"
require "../domain/errors"

module Ctt::Transforming
  include ErrorMacros

  located_error TypeMismatchError, field : String, types : Array(String), given : String,
    message: "'#{field}' takes #{TypeMismatchError.named(types)}, not #{given}" do
    HASH_ENTRIES = "hash entries"

    def self.named(types : Array(String)) : String
      (types - [Domain::Schema::TYPE_NULL]).map { |type| named(type) }.join(" or ")
    end

    def self.named(type : String) : String
      type == Domain::Schema::TYPE_HASH ? HASH_ENTRIES : Domain::Naming.article(type)
    end
  end

  abstract class CallFailedError < Diagnostics::SheetError
    CODE = "call-failed"
  end

  sheet_error AnyNodeTypeAttributeError < Diagnostics::SheetError, attribute : String, attributes : Enumerable(String),
    message: "no node type has an attribute '#{attribute}'#{Diagnostics::Hint.for(attribute, attributes)}" do
    CODE = UnknownAttributeError::CODE
  end

  sheet_error FitsNoNodeError < Diagnostics::SheetError, selectors : String, attribute : String,
    message: "none of the nodes '#{selectors}' hits has '#{attribute}'" do
    CODE = UnknownAttributeError::CODE
  end

  sheet_error PlaceAttributeError < Diagnostics::SheetError, place : String, attribute : String,
    message: "'::#{place}' has no attribute '#{attribute}', only '#{Places::CONTENT}'" do
    CODE = UnknownAttributeError::CODE
  end

  located_error DuplicateIdError, field : String, id : String, holder : String? = nil,
    message: DuplicateIdError.problem(field, id, holder) do
    def self.problem(field : String, id : String, holder : String?) : String
      return "'#{field}' already has an item '#{id}'" unless holder

      "'#{field}' can't hold '#{id}', which '#{holder}' holds"
    end
  end

  located_error CustomNodeError < TypeMismatchError, field : String, given : String,
    message: "'#{field}' takes values, not #{given}"
  located_error EntriesExpectedError < TypeMismatchError, field : String, given : String,
    message: "'#{field}' takes #{TypeMismatchError::HASH_ENTRIES}, not #{given}"
  sheet_error ExtensionSelectorError, name : String, held : String,
    message: "'#{name}' is #{held}; '[#{name}]' tests its value"
  sheet_error FillOutsideMapError, field : String, function : String,
    message: "'#{field}' builds its #{field}; #{function}() gives existing ones"

  located_error GeneratedIdError, node_type : String, key : String,
    message: "#{node_type} declares no ID, so it can't take the key '#{key}'"
  sheet_error IdEditedError, attribute : String, message: "'#{attribute}' is the node's ID and can't be given"
  sheet_error LayerOnBothAxesError, name : String, axis : String,
    message: "'#{name}' is already a #{axis}; a layer is a tier or a level, not both"
  located_error NoEmptyValueError < TypeMismatchError, field : String, type : String,
    message: "'#{field}' is #{Domain::Naming.article(type)} and has no empty value"
  sheet_error NoHitError, selectors : String, rule_at : Position? = nil, message: "'#{selectors}' hits no node",
    hint: Output::Question.new(Result::PASS_SOURCE, (rule_at || position).to_s, misses: true)
  sheet_error NoRuleError, only_nested : Bool = false,
    message: "no rule starts here#{only_nested ? "; its block holds only nested rules" : ""}"
  located_error NotBuiltTargetError < Domain::UnbuiltError, target : String,
    message: "'inspect #{target}' is not supported yet"
  located_error RequiredMissingError, node : Domain::Node?, attribute : String, by_rule : Bool = false,
    message: "#{RequiredMissingError.owner(node)} is missing '#{attribute}', " \
             "but #{by_rule ? "this rule" : "the schema"} requires it",
    hint: RequiredMissingError.next_step(node, attribute) do
    def self.owner(node : Domain::Node?) : String
      node ? "#{node.node_type.keyword} '#{node.shown_ref_id}'" : Domain::Schema::ROOT_SHOWN
    end

    def self.next_step(node : Domain::Node?, attribute : String) : Diagnostics::NextStep?
      node.try do |found|
        Output::Question.new(Result::PASS_SOURCE, "#{found.shown_ref_id}::#{attribute}", id: true, misses: true)
      end
    end
  end

  abstract class InvalidOrderError < Diagnostics::SheetError
    CODE = "invalid-order"
  end

  sheet_error SecondLayerError < InvalidOrderError, axis : String, name : String,
    message: "one #{axis} is enough; '#{name}' is the second"
  sheet_error SelectorOnValueError, name : String, held : String, list : Bool,
    message: "'#{name}' is #{held}, not #{list ? "nodes" : "a node"}; selectors after it test nothing"
  sheet_error SourceTypeOnSourceError, node_type : String,
    message: "write the type as a type selector, '#{node_type}', not ':#{node_type}'"
  located_error TooManyNodesError, field : String, node_type : String, nodes : Array(Domain::Node),
    message: "'#{field}' takes one #{node_type}, not #{nodes.size}: " \
             "#{nodes.join(", ") { |node| "'#{node.shown_ref_id}'" }}"
  sheet_error TierAfterLevelError < InvalidOrderError, message: "the tier goes before the level"
  sheet_error InsideGlobalError < InvalidOrderError, message: "an order inside a global one is global too"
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
  located_error WrongNodeTypeError, field : String, node_type : String, node : Domain::Node,
    message: "'#{field}' takes #{Domain::Naming.article(node_type)}, " \
             "not #{node.node_type.keyword} '#{node.shown_ref_id}'"
end
