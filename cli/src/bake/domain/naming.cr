module Bake::Domain
  module Naming
    def self.pascal(kebab : String) : String
      kebab.split('-', remove_empty: true).map(&.capitalize).join
    end

    def self.kebab(pascal : String) : String
      pascal.gsub(/(?<=[a-z0-9])([A-Z])/, "-\\1").downcase
    end

    def self.matches?(kebab : String, name : String) : Bool
      kebab.delete('-').compare(name, case_insensitive: true).zero?
    end
  end
end
