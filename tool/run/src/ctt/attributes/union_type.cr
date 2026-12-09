module Ctt::Attributes
  struct UnionType
    def marked?(value : Trees::Value?) : Bool
      return false if value.nil? || value.none? || value.raw == false
      return false unless DataType.takes?(marks, value)

      value_types.none? { |type| !marks.includes?(type) && type.takes?(value) }
    end
  end
end
