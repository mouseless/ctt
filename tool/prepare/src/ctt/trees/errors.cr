require "../diagnostics/errors"

module Ctt::Trees
  include ErrorMacros

  located_error DuplicateIdError, attribute : String, id : String, holder : String? = nil,
    message: DuplicateIdError.problem(attribute, id, holder) do
    def self.problem(attribute : String, id : String, holder : String?) : String
      return "'#{attribute}' already has an item '#{id}'" unless holder

      "'#{attribute}' can't hold '#{id}', which '#{holder}' holds"
    end
  end

  located_error GeneratedIdError, node_type : String, key : String,
    message: "#{node_type} declares no ID, so it can't take the key '#{key}'"
  located_error IdMismatchError, attribute : String, key : String, id : String,
    message: "'#{attribute}' entry '#{key}' holds the ID '#{id}'; its key is its ID"
  sheet_error IdEditedError, attribute : String, message: "'#{attribute}' is the node's ID and can't be given"
end
