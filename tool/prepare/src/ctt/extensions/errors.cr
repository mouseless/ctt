require "../diagnostics/errors"

module Ctt::Extensions
  include ErrorMacros

  sheet_error FillOutsideMapError, attribute : String, function : String, removes : Bool = false, values : Bool = false,
    message: values ? "'#{attribute}' fills its values; #{function}() takes out found ones" : "'#{attribute}' builds its #{attribute}; #{function}() #{removes ? "takes out" : "gives"} existing ones"
end
