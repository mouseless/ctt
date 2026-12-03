module Ctt::Selectors
  enum AttributeMatcher
    def on_items? : Bool
      case self
      in .includes? then true
      in .equal?, .prefix?, .suffix?, .substring?,
         .less?, .less_or_equal?, .greater?, .greater_or_equal?
        false
      end
    end

    def on_text? : Bool
      case self
      in .prefix?, .suffix?, .substring? then true
      in .equal?, .includes?, .less?, .less_or_equal?, .greater?, .greater_or_equal?
        false
      end
    end

    def on_numbers? : Bool
      case self
      in .less?, .less_or_equal?, .greater?, .greater_or_equal? then true
      in .equal?, .prefix?, .suffix?, .substring?, .includes?   then false
      end
    end
  end
end
