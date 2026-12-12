module Ctt::Selectors
  abstract struct MemberSelector
    abstract def schemas(own : Schemas::Schema, source : Schemas::Schema?) : {Schemas::Schema?, Schemas::Schema?}
  end

  struct FamilySelector
    def schemas(own : Schemas::Schema, source : Schemas::Schema?) : {Schemas::Schema?, Schemas::Schema?}
      {own, source}
    end
  end

  struct SourceFamilySelector
    def schemas(own : Schemas::Schema, source : Schemas::Schema?) : {Schemas::Schema?, Schemas::Schema?}
      {source, own}
    end
  end
end
