module Ctt::Domain
  module Naming
    CUSTOM_PREFIX = "--"
    WORDS         = {Schema::TYPE_LIST => "list", Schema::TYPE_HASH => "hash"}

    def self.pascal(kebab : String) : String
      kebab.split('-', remove_empty: true).map(&.capitalize).join
    end

    def self.camel(kebab : String) : String
      pascal = pascal(kebab)

      pascal.empty? ? pascal : pascal[0].downcase + pascal[1..]
    end

    def self.article(type : String) : String
      word = WORDS.fetch(type, type)
      "#{word.starts_with?(/[aeiou]/) ? "an" : "a"} #{word}"
    end

    def self.kebab(pascal : String) : String
      pascal.gsub(/(?<=[a-z0-9])([A-Z])/, "-\\1").gsub(/(?<=[A-Z])([A-Z][a-z])/, "-\\1").downcase
    end

    def self.custom?(name : String) : Bool
      name.starts_with?(CUSTOM_PREFIX)
    end

    def self.key(name : String) : String
      return name if custom?(name)

      kebab(name)
    end

    def self.same?(name : String, other : String) : Bool
      name == other || Names.id(name) == Names.id(other)
    end

    def self.selector_name(text : String) : String
      kebab = kebab(text)
      return kebab if kebab.matches?(/\A[a-z][a-z0-9-]*\z/) && key(kebab) == key(text)

      "`#{text}`"
    end

    def self.field(object : Hash(String, JSON::Any), name : String) : JSON::Any?
      object[name]? || begin
        id = Names.id(name)
        object.find { |field, _| Names.id(field) == id }.try(&.[1])
      end
    end
  end
end
