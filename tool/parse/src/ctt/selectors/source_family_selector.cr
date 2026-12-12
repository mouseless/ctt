require "./member_selector"

module Ctt::Selectors
  struct SourceFamilySelector < MemberSelector
    NAME = "source-family"
    TREE = "source"

    def kind : String
      "#{TREE} #{FamilySelector::NAME}"
    end

    def other_tree : String
      "target"
    end

    def counterpart : MemberSelector
      FamilySelector.new(name, position)
    end

    def type_selector : TypeSelector
      TypeSelector.new(name, position, pseudo: true)
    end

    def source? : Bool
      true
    end

    private def long_name : String
      NAME
    end

    private def short_mark : String
      ":#{MARK}"
    end
  end
end
