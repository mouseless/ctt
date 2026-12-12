require "./member_selector"

module Ctt::Selectors
  struct FamilySelector < MemberSelector
    NAME = "family"

    def kind : String
      NAME
    end

    def other_tree : String
      SourceFamilySelector::TREE
    end

    def counterpart : MemberSelector
      SourceFamilySelector.new(name, position)
    end

    def type_selector : TypeSelector
      TypeSelector.new(name, position)
    end

    private def long_name : String
      NAME
    end

    private def short_mark : String
      MARK
    end
  end
end
