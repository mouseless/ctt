require "../error"

module Ctt::Diagnostics
  located_error TreeError, problem : String, message: problem

  abstract class UnbuiltError < Error
    CODE = "not-supported"
  end
end
