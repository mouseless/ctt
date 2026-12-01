module Ctt::Extensions
  sheet_error NothingBuiltError, attribute : String, selectors : String,
    message: "'#{attribute}' builds nothing, as none of the nodes '#{selectors}' hits has a source for it"
end
