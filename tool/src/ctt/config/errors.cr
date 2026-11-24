require "../attributes/errors"
require "../diagnostics/errors"

module Ctt::Config
  include ErrorMacros

  located_error CustomNodeError < Attributes::TypeMismatchError, attribute : String, given : String,
    message: "'#{attribute}' takes values, not #{given}"
  sheet_error UnknownSettingError < Diagnostics::UnknownNameError, name : String,
    message: "unknown setting '#{name}'#{name.naming.hint(Settings::SETTING_NAMES)}"
end
