module Ctt::Attributes
  abstract struct CollectionShape
  end

  struct ArrayShape < CollectionShape
  end

  struct PlusShape < CollectionShape
  end

  struct HashShape < CollectionShape
  end
end
