module Ctt::Output
  record Question,
    rule_kind : String,
    selector : String,
    id : Bool = false,
    misses : Bool = false,
    misses_selector : String? = nil do
    include Diagnostics::NextStep
  end
end
