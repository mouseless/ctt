require "../error"

module Ctt::Diagnostics
  abstract class UnbuiltError < Error
    CODE = "not-supported"
  end

  located_error TreeError, problem : String, message: problem
end
