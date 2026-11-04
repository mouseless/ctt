module Bake::Domain
  # A `$def` of the metamodel that holds annotations; `children` are its
  # fields listing other kinds, `references` its fields holding another
  # member's full id (`x-ref`), `defaults` fill missing fields on load, and
  # `fields` are every property it declares.
  record Kind, name : String, children : Array({String, String}), references : Hash(String, String), defaults : Hash(String, JSON::Any),
    fields : Array(String) = [] of String do
    # The field a sheet's name means: `is-public` is `isPublic`.
    def field(name : String) : String?
      fields.find { |field| Naming.key(field) == Naming.key(name) }
    end

    def keyword : String
      Naming.kebab(name)
    end
  end
end
