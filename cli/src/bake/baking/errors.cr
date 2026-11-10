require "../diagnostics/errors"

module Bake::Baking
  include ErrorMacros

  sheet_error BareNameError, text : String, message: "expected a value, found '#{text}'; quote text, as in \"#{text}\""

  sheet_error ChildrenFieldError, field : String, message: "'#{field}' holds the member's children and can't be set"

  # A field's value against the schema's JSON Schema types: "'rank' takes
  # an integer, not 1.5".

  sheet_error IdEditedError, message: "'#{Domain::Node::NAME}' is the node's ID and can't be given"
  sheet_error KindPseudoError, kind : String, message: "write the kind as the element, '#{kind}', not ':#{kind}'"
  sheet_error LayerAxisError, name : String, axis : String, message: "'#{name}' is already a #{axis}; a layer is a tier or a level, not both"

  # A non-nullable property still unset when the run ends, reported where
  # the annotation came from: a rule, or else the tree's file.
  located_error MissingPropertyError, node : Domain::Node, named : String, property : String,
    message: "'#{named}' of #{node.kind.keyword} '#{node.ref_id}' has no '#{property}', which isn't nullable",
    hint: Diagnostics::AskInspect.new(Result::SOURCE, "#{node.ref_id}::#{named}", property, id: true, misses: true)

  sheet_error MissingTypeError, name : String, message: "'#{name}' needs a type, as in '#{name}: string'"
  sheet_error MixedEditsError, message: "every selector of the list must edit the same annotation, or none"
  sheet_error NoRuleError, message: "no rule starts here"
  # A target block inspect can't answer for yet.
  located_error NotBuiltTargetError, target : String, message: "'inspect #{target}' is not supported yet"
  sheet_error NotOptionalError, property : String, message: "'#{property}' can't be none"
  sheet_error PseudoElementNotLastError, part : String, last : String, kind : String,
    message: "'::#{part}' can only end a selector; move it after '#{last}' to edit the #{kind}'s '#{part}'"
  sheet_error ReferenceFieldError, field : String, message: "'#{field}' references another member and can't be set"
  sheet_error RemoveBlockError, message: "'remove' takes no block"
  located_error RequiredMissingError, node : Domain::Node, attribute : String, message: "#{node.kind.keyword} '#{node.ref_id}' has no '#{attribute}', which is required"

  sheet_error TypeMismatchError, field : String, types : Array(String), given : String,
    message: "'#{field}' takes #{types.map { |type| TypeMismatchError.article(type) }.join(" or ")}, not #{given}" do
    def self.article(type : String) : String
      "#{type.starts_with?(/[aeiou]/) ? "an" : "a"} #{type}"
    end
  end

  # An annotation unknown to the run; a hint only where a name is offered.
  sheet_error UnknownAnnotationError, name : String, candidates : Enumerable(String) = [] of String, message: "unknown annotation '#{name}'#{Diagnostics::Hint.for(name, candidates)}"
  # An unknown kind, with the schema's kinds listed: a reader without the
  # schema learns them from one `bake check`. Past `LISTED`, the closest.
  sheet_error UnknownAttributeError, kind : String, attribute : String, attributes : Enumerable(String),
    message: "#{kind} has no attribute '#{attribute}'#{Diagnostics::Hint.for(attribute, attributes)}"
  sheet_error UnknownKindError < Diagnostics::UnknownNameError, kind : String, kinds : Enumerable(String), message: UnknownKindError.text(kind, kinds.to_a) do
    LISTED = 5

    def self.text(kind : String, kinds : Array(String)) : String
      text = "unknown kind '#{kind}'"
      hint = Diagnostics::Hint.for(kind, kinds)
      return text + hint if kinds.empty?

      listed = listed(kind, kinds)
      hint.empty? ? "#{text}; the #{listed}" : "#{text}#{hint} The #{listed}"
    end

    # "schema's kinds are a, b and c"; past `LISTED`, the closest to `kind`,
    # a tie kept in the schema's order.
    private def self.listed(kind : String, kinds : Array(String)) : String
      return "schema's only kind is #{kinds.first}" if kinds.size == 1
      return "schema's kinds are #{joined(kinds)}" if kinds.size <= LISTED

      closest = kinds.each_with_index.to_a.sort_by { |name, index| {Levenshtein.distance(kind, name), index} }

      "closest kinds are #{joined(closest.first(LISTED).map(&.[0]))} (#{kinds.size} in all)"
    end

    private def self.joined(names : Array(String)) : String
      "#{names[...-1].join(", ")} and #{names.last}"
    end
  end
  sheet_error UnknownLayerError, name : String, names : Enumerable(String), message: "unknown tier or level '#{name}'#{Diagnostics::Hint.for(name, names)}"
  sheet_error UnknownPropertyError, named : String, property : String, properties : Enumerable(String), message: "'#{named}' has no property '#{property}'#{Diagnostics::Hint.for(property, properties)}"
  sheet_error UnknownTypeError, type : String, message: "unknown type '#{type}'#{Diagnostics::Hint.for(type, Compiler::TYPES)}"
  sheet_error VerbOnAnnotationError, verb : String, part : String, named : String, kind : String,
    message: "'#{verb}' can't go on an annotation; drop '::#{part}' to #{verb} '#{named}' #{verb == Compiler::ADD ? "to" : "from"} the #{kind}"
  sheet_error WrongTargetError, named : String, targets : Array(String), kind : String, message: "'#{named}' goes on #{targets.join(" or ")}, not #{kind}"
  sheet_error WrongValueTypeError, property : String, type : String, given : String, message: "'#{property}' takes a #{type}, not a #{given}"
end
