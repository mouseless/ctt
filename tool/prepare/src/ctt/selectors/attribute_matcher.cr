module Ctt::Selectors
  enum AttributeMatcher
    def on_items? : Bool
      case self
      in .includes?                               then true
      in .equal?, .prefix?, .suffix?, .substring? then false
      end
    end

    def on_text? : Bool
      case self
      in .prefix?, .suffix?, .substring? then true
      in .equal?, .includes?             then false
      end
    end
  end
end
