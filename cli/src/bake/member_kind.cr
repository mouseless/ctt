module Bake
  enum MemberKind
    Type
    Property
    Method
    Parameter

    def keyword : String
      to_s.downcase
    end
  end
end
