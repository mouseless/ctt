module Bake::Domain
  # A property an annotation declares: its type, and whether it may be empty.
  record Property, type : String, nullable : Bool

  # An annotation as `define annotation` declares it: the kinds it may sit on,
  # whether `add` appends, and its typed properties.
  record AnnotationType, name : String, targets : Array(String), multiple : Bool, properties : Hash(String, Property) do
    # The name the model keys it by: `ui-route` is `uiRoute`.
    def key : String
      Naming.camel(name)
    end
  end
end
