module Ctt::Attributes
  abstract struct UnionKind
    struct Value < UnionKind
    end

    def self.of(types : Array(DataType)) : UnionKind
      Value.new
    end
  end
end
