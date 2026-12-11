module Ctt::Syntax
  record ContentPlace,
    attribute : String,
    entries : Bool = false,
    key : Selectors::IdSelector? = nil,
    loose : Bool = false,
    kept : PseudoNode? = nil do
    def picks? : Bool
      !kept.nil? || (entries && !key.nil?)
    end
  end
end
