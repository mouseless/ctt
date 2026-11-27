module Ctt::Trees
  abstract struct TreeName
    def self.parse?(text : String) : TreeName?
      Syntax::TreeName.parse?(text).try { |name| of(name) }
    end
  end
end
