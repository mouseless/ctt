require "../diagnostics/errors"

module Ctt::Layers
  include ErrorMacros

  abstract class InvalidOrderError < Diagnostics::SheetError
    CODE = "invalid-order"
  end

  sheet_error InsideGlobalError < InvalidOrderError, message: "an order inside a global one is global too"
  sheet_error LayerOnBothAxesError, name : String, axis : String,
    message: "'#{name}' is already a #{axis}; a layer is a tier or a level, not both"
  sheet_error SecondLayerError < InvalidOrderError, axis : String, name : String,
    message: "one #{axis} is enough; '#{name}' is the second"
  sheet_error TierAfterLevelError < InvalidOrderError, message: "the tier goes before the level"
  sheet_error UnknownLayerError < Diagnostics::UnknownNameError, name : String, names : Enumerable(String),
    message: "unknown tier or level '#{name}'#{name.naming.hint(names)}"
end
