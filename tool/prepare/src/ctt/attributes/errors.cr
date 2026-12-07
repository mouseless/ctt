require "../diagnostics/errors"

module Ctt::Attributes
  include ErrorMacros

  sheet_error AmbiguousNameError, name : String, node_type : String, keys : Array(String),
    message: "'#{name}' names two keys of #{node_type}; escape one in backticks: " \
             "#{keys.map { |key| "`#{key}`" }.join(" or ")}"

  located_error TypeMismatchError, attribute : String?, types : Array(String), given : String,
    message: "#{TypeMismatchError.holder(attribute)} takes #{TypeMismatchError.named(types)}, not #{given}" do
    HASH_ENTRIES = "hash entries"

    def self.holder(attribute : String?) : String
      attribute ? "'#{attribute}'" : Schemas::Schema::ROOT_NAME
    end

    def self.named(types : Array(String)) : String
      (types - [Schemas::Schema::TYPE_NULL]).map { |type| named(type) }.join(" or ")
    end

    def self.named(type : String) : String
      type == Schemas::Schema::TYPE_HASH ? HASH_ENTRIES : DataType.shown(type)
    end
  end

  located_error JsonExpectedError < TypeMismatchError, attribute : String, given : String, written : String,
    message: "'#{attribute}' takes #{JsonType::SHOWN}, not #{given}; write #{Syntax::Value::WORD_JSON}(#{written})"

  located_error JsonNodeError < TypeMismatchError, given : String,
    message: "'#{Syntax::Value::WORD_JSON}()' takes values, not #{given}"

  located_error KeyMismatchError < TypeMismatchError, attribute : String, given : String,
    message: "a key of '#{attribute}' takes a string, not #{given}"

  located_error CustomNodeError < TypeMismatchError, attribute : String, given : String,
    message: "'#{attribute}' takes values, not #{given}"

  located_error NoEmptyValueError < TypeMismatchError, attribute : String, type : String,
    message: "'#{attribute}' is #{type.naming.article} and has no empty value"

  sheet_error UnknownAttributeError, node_type : String, attribute : String, attributes : Enumerable(String),
    message: "#{node_type} has no attribute '#{attribute}'#{attribute.naming.hint(attributes)}"
end
