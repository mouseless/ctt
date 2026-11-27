module Ctt::Sheets
  struct Naming
    def value_in(object : Hash(String, JSON::Any)) : JSON::Any?
      object[@name]? || object.find { |attribute_key, _| attribute_key.naming.id == id }.try(&.[1])
    end
  end
end
