module Ctt::Sheets
  struct Naming
    def selector_name : String
      kebab = self.kebab
      return kebab if kebab.matches?(/\A[a-z][a-z0-9-]*\z/) && kebab.naming.key == key

      "`#{@name.gsub('`', "``")}`"
    end
  end
end
