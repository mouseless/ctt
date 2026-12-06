module Ctt::Diagnostics
  record Question,
    rule_kind : String,
    selector : String,
    id : Bool = false,
    misses : Bool = false,
    misses_selector : String? = nil,
    entry : String? = nil,
    libs : Array(String) = [] of String do
    include NextStep
  end
end
