module Bake::Domain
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

    # A field by a sheet's name: `is-public` finds `isPublic`.
    def self.field(object : Hash(String, JSON::Any), name : String) : JSON::Any?
      object[name]? || object.find { |field, _| key(field) == key(name) }.try(&.[1])
    end
  end
end
