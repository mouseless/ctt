require "../diagnostics/errors"

module Ctt::Extensions
  include ErrorMacros

  sheet_error FillOutsideMapError, attribute : String, function : String,
    message: "'#{attribute}' builds its #{attribute}; #{function}() gives existing ones"
end
