module Ctt::Diagnostics
  record RaiseMaxDepth, depth : Int32 do
    include NextStep
  end
end
