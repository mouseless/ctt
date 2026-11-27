module Ctt::Attributes
  record CustomAttributes,
    names : Set(String) = Set(String).new,
    ruled : Set(String) = Set(String).new,
    config : Hash(String, Syntax::CustomAttribute) = {} of String => Syntax::CustomAttribute
end
