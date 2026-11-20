module Ctt::Domain
  module Naming
    def self.pascal(kebab : String) : String
      kebab.split('-', remove_empty: true).map(&.capitalize).join
    end

    def self.camel(kebab : String) : String
      pascal = pascal(kebab)

      pascal.empty? ? pascal : pascal[0].downcase + pascal[1..]
    end

    # A data type or a node type as a noun, its article first: "an integer".
    def self.article(type : String) : String
      "#{type.starts_with?(/[aeiou]/) ? "an" : "a"} #{type}"
    end

    def self.kebab(pascal : String) : String
      pascal.gsub(/(?<=[a-z0-9])([A-Z])/, "-\\1").gsub(/(?<=[A-Z])([A-Z][a-z])/, "-\\1").downcase
    end

    # What names that find each other share: `order-line` and `OrderLine`
    # are both `orderline`.
    def self.key(name : String) : String
      name.delete('-').downcase
    end

    def self.same?(name : String, other : String) : Bool
      name == other || Names.id(name) == Names.id(other)
    end

    # A given ID or a key as a selector writes it: kebab-cased where that
    # finds it, anything else in backticks.
    def self.selector_name(text : String) : String
      kebab = kebab(text)
      return kebab if kebab.matches?(/\A[a-z][a-z0-9-]*\z/) && key(kebab) == key(text)

      "`#{text}`"
    end

    # A field by a sheet's name: `is-public` finds `isPublic`.
    def self.field(object : Hash(String, JSON::Any), name : String) : JSON::Any?
      object[name]? || begin
        id = Names.id(name)
        object.find { |field, _| Names.id(field) == id }.try(&.[1])
      end
    end
  end
end
