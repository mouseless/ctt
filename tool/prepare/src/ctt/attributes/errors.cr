require "../diagnostics/errors"

module Ctt::Attributes
  include ErrorMacros

  sheet_error AmbiguousNameError, name : String, node_type : String, keys : Array(String),
    message: "'#{name}' names two keys of #{node_type}; escape one in backticks: " \
             "#{keys.map { |key| "`#{key}`" }.join(" or ")}"

  sheet_error AmbiguousEnumNameError < ::Ctt::Diagnostics::SheetError,
    name : String, attribute : String, names : Array(String),
    message: "'#{name}' names two names '#{attribute}' lists; escape one in backticks: " \
             "#{names.map { |listed| "`#{listed}`" }.join(" or ")}" do
    CODE = AmbiguousNameError::CODE
  end

  located_error MixedTypeError, read : String, given : String, attribute : String,
    message: "'#{read}' may hold #{given}, which '#{attribute}' doesn't take"

  located_error TypeMismatchError, attribute : String?, types : Taken, given : String, tip : String? = nil,
    written : String? = nil, listed : Bool = false,
    message: "#{TypeMismatchError.holder(attribute)} takes #{TypeMismatchError.named(types, listed)}, not #{given}" \
             "#{written.try { |text| "; write #{text}" }}#{TypeMismatchError.hint(types, given, listed)}" \
             "#{TypeMismatchError.tipped(tip)}" do
    HASH_ENTRIES = "hash entries"

    def self.tipped(tip : String?) : String
      tip.try { |text| " (tip: #{text})" } || ""
    end

    def self.key_tip(text : String, keyword : String) : String
      "'\"#{text}\" #{keyword}' gives it as #{keyword.naming.article}'s key"
    end

    def self.holder(attribute : String?) : String
      attribute ? "'#{attribute}'" : Schemas::Schema::ROOT_NAME
    end

    def self.named(types : Taken, listed : Bool = false) : String
      shown = types.compact_map { |type| named(type, listed) unless type == Schemas::Schema::TYPE_NULL }

      Ctt::Wording.listed(shown, "or")
    end

    def self.hint(types : Taken, given : String, listed : Bool) : String
      return "" unless listed

      DataType.enum_of(DataType.data(types)).try { |listing| given.naming.hint(listing.names) } || ""
    end

    def self.named(type : DataType, listed : Bool = false) : String
      listed ? type.shown_listed : type.shown_taken
    end

    def self.named(type : String, listed : Bool = false) : String
      type == Schemas::Schema::TYPE_HASH ? HASH_ENTRIES : DataType.shown(type)
    end
  end

  located_error JsonExpectedError < TypeMismatchError, attribute : String, given : String, written : String,
    message: "'#{attribute}' takes #{JsonType::SHOWN}, not #{given}" \
             "#{TypeMismatchError.tipped("#{Syntax::Value::WORD_JSON}(#{written}) gives it as #{JsonType::SHOWN}")}"

  located_error JsonNodeError < TypeMismatchError, given : String,
    message: "'#{Syntax::Value::WORD_JSON}()' takes values, not #{given}"

  located_error KeyMismatchError < TypeMismatchError, attribute : String, given : String, tip : String? = nil,
    message: "a key of '#{attribute}' takes a string, not #{given}#{TypeMismatchError.tipped(tip)}"

  located_error CustomNodeError < TypeMismatchError, attribute : String, given : String,
    message: "'#{attribute}' takes values, not #{given}"

  located_error NoEmptyValueError < TypeMismatchError, attribute : String, shown : String,
    message: "'#{attribute}' is #{shown} and has no empty value"

  sheet_error UnknownAttributeError, node_type : String, attribute : String, attributes : Enumerable(String),
    message: "#{node_type} has no attribute '#{attribute}'#{attribute.naming.hint(attributes)}"
end
