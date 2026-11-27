require "../error"

module Ctt::Diagnostics
  sheet_error InvalidJsonError, problem : String, message: problem.sub(WHERE, "") do
    WHERE = / at line \d+, column \d+\z/
  end

  located_error TreeError, problem : String, message: problem

  abstract class UnbuiltError < Error
    CODE = "not-supported"
  end
end
