require "../error"

module Ctt::Diagnostics
  abstract class UnbuiltError < Error
    CODE = "not-supported"
  end
end
