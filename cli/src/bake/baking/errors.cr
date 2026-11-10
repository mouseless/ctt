require "../diagnostics/errors"

module Bake::Baking
  include ErrorMacros

  sheet_error BareNameError, text : String, message: "expected a value, found '#{text}'; quote text, as in \"#{text}\""

  sheet_error ChildrenFieldError, field : String, message: "'#{field}' holds the member's children and can't be set"

  sheet_error IdEditedError, message: "'#{Domain::Node::NAME}' is the node's ID and can't be given"
  sheet_error KindPseudoError, kind : String, message: "write the kind as the element, '#{kind}', not ':#{kind}'"
  sheet_error LayerAxisError, name : String, axis : String,
    message: "'#{name}' is already a #{axis}; a layer is a tier or a level, not both"
  sheet_error NoRuleError, message: "no rule starts here"
  # A target block inspect can't answer for yet.
  located_error NotBuiltTargetError, target : String, message: "'inspect #{target}' is not supported yet"
  sheet_error ReferenceFieldError, field : String, message: "'#{field}' references another member and can't be set"
  located_error RequiredMissingError, node : Domain::Node, attribute : String,
    message: "#{node.kind.keyword} '#{node.ref_id}' needs a value for '#{attribute}'"

  # A field's value against the schema's JSON Schema types: "'rank' takes
  # an integer, not 1.5", given by a rule or read from a tree.
  located_error TypeMismatchError, field : String, types : Array(String), given : String,
    message: "'#{field}' takes #{types.map { |type| TypeMismatchError.article(type) }.join(" or ")}, not #{given}" do
    def self.article(type : String) : String
      "#{type.starts_with?(/[aeiou]/) ? "an" : "a"} #{type}"
    end
  end

  sheet_error UnknownAttributeError, kind : String, attribute : String, attributes : Enumerable(String),
    message: "#{kind} has no attribute '#{attribute}'#{Diagnostics::Hint.for(attribute, attributes)}"
  # An unknown kind, with the schema's kinds listed: a reader without the
  # schema learns them from one `bake check`. Past `LISTED`, the closest.
  sheet_error UnknownKindError < Diagnostics::UnknownNameError, kind : String, kinds : Enumerable(String),
    message: UnknownKindError.text(kind, kinds.to_a) do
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
  sheet_error UnknownLayerError, name : String, names : Enumerable(String),
    message: "unknown tier or level '#{name}'#{Diagnostics::Hint.for(name, names)}"
end
