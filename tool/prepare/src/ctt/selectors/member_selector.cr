module Ctt::Selectors
  abstract class MemberSelector
    abstract def schemas(own : Schemas::Schema, source : Schemas::Schema?) : {Schemas::Schema?, Schemas::Schema?}
  end

  class FamilySelector
    def schemas(own : Schemas::Schema, source : Schemas::Schema?) : {Schemas::Schema?, Schemas::Schema?}
      {own, source}
    end
  end

  class SourceFamilySelector
    def schemas(own : Schemas::Schema, source : Schemas::Schema?) : {Schemas::Schema?, Schemas::Schema?}
      {source, own}
    end
  end
end
