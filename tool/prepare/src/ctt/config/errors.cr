require "../diagnostics/errors"

module Ctt::Config
  include ErrorMacros

  sheet_error UnknownSettingError < Diagnostics::UnknownNameError, name : String,
    message: "unknown setting '#{name}'#{name.naming.hint(Settings::SETTING_NAMES)}"
end
