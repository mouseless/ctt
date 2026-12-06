module Ctt::Diagnostics
  record RaiseMaxDepth, depth : Int32, entry : String? = nil, libs : Array(String) = [] of String do
    include NextStep
  end
end
