require "../diagnostics/errors"

module Ctt::Extensions
  include ErrorMacros

  sheet_error FillOutsideMapError, attribute : String, function : String, removes : Bool = false, values : Bool = false,
    changes : Bool = false,
    message: if changes
      "'#{attribute}' holds child nodes; a target rule can't add, take out or reorder them, as #{function} does"
    elsif values
      "'#{attribute}' fills its values; #{function}() takes out found ones"
    else
      "'#{attribute}' builds its #{attribute}; #{function}() #{removes ? "takes out" : "gives"} existing ones"
    end
end
