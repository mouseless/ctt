module Bake::Domain
  # A `$def` of the metamodel that holds annotations; `children` are its
  # fields listing other kinds, `references` its fields holding another
  # member's full id (`x-ref`), and `defaults` fill missing fields on load.
  record Kind, name : String, children : Array({String, String}), references : Hash(String, String), defaults : Hash(String, JSON::Any) do
    def keyword : String
      Naming.kebab(name)
    end
  end
end
