require "../diagnostics/errors"

module Bake::Baking
  include ErrorMacros

  sheet_error BareNameError, text : String, message: "expected a value, found '#{text}'; quote text, as in \"#{text}\""

  sheet_error ChildrenFieldError, field : String, message: "'#{field}' holds the member's children and can't be set"

  # A field's value against the metamodel's JSON Schema types: "'rank' takes
  # an integer, not 1.5".
  sheet_error FieldTypeError, field : String, types : Array(String), given : String,
    message: "'#{field}' takes #{types.map { |type| FieldTypeError.article(type) }.join(" or ")}, not #{given}" do
    def self.article(type : String) : String
      "#{type.starts_with?(/[aeiou]/) ? "an" : "a"} #{type}"
    end
  end

  sheet_error IdFieldError, message: "'name' is the member's id and can't be set"
  sheet_error KindPseudoError, kind : String, message: "write the kind as the element, '#{kind}', not ':#{kind}'"
  sheet_error LayerAxisError, name : String, axis : String, message: "'#{name}' is already a #{axis}; a layer is a tier or a level, not both"

  # A non-nullable property still unset when the run ends, reported where
  # the annotation came from: a rule, or else the model's file.
  located_error MissingPropertyError, member : Domain::Member, named : String, property : String,
    message: "#{member.label}'s #{named} has no #{property}, which isn't nullable",
    hint: Diagnostics::AskInspect.new(Result::ANNOTATIONS, "#{member.full_id}::#{named}", property, id: true, misses: true)

  sheet_error MissingTypeError, name : String, message: "'#{name}' needs a type, as in '#{name}: string'"
  sheet_error MixedEditsError, message: "every selector of the list must edit the same annotation, or none"
  sheet_error NoRuleError, message: "no rule starts here"
  # A target block inspect can't answer for yet.
  located_error NotBuiltTargetError, target : String, message: "'inspect #{target}' is not supported yet"
  sheet_error NotNullableError, property : String, message: "'#{property}' can't be none"
  sheet_error PseudoElementNotLastError, part : String, last : String, kind : String,
    message: "'::#{part}' can only end a selector; move it after '#{last}' to edit the #{kind}'s #{part}"
  sheet_error ReferenceFieldError, field : String, message: "'#{field}' references another member and can't be set"
  sheet_error RemoveBlockError, message: "'remove' takes no block"

  # An annotation unknown to the run; a hint only where a name is offered.
  sheet_error UnknownAnnotationError, name : String, candidates : Enumerable(String) = [] of String, message: "unknown annotation '#{name}'#{Diagnostics::Hint.for(name, candidates)}"
  sheet_error UnknownFieldError, kind : String, field : String, message: "'#{kind}' has no field '#{field}'"
  # An unknown kind, with the metamodel's kinds listed: a reader without the
  # metamodel learns them from one `bake check`.
  sheet_error UnknownKindError, kind : String, kinds : Enumerable(String), message: UnknownKindError.text(kind, kinds.to_a) do
    def self.text(kind : String, kinds : Array(String)) : String
      text = "unknown kind '#{kind}'"
      hint = Diagnostics::Hint.for(kind, kinds)
      return text + hint if kinds.empty?

      listed = kinds.size == 1 ? "only kind is #{kinds.first}" : "kinds are #{kinds[...-1].join(", ")} and #{kinds.last}"
      hint.empty? ? "#{text}; the metamodel's #{listed}" : "#{text}#{hint} The metamodel's #{listed}"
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
