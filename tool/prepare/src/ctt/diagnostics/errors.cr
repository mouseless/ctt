require "../error"

module Ctt::Diagnostics
  sheet_error InvalidJsonError, problem : String, message: InvalidJsonError.worded(problem) do
    WHERE = / at line \d+, column \d+\z/
    CHAR  = /\AUnexpected char /
    END   = "unexpected token '<EOF>'"

    def self.worded(problem : String) : String
      said = problem.sub(WHERE, "")
      return "unexpected end of file" if said == END

      said.sub(CHAR, "unexpected character ")
    end
  end

  located_error TreeError, problem : String, message: problem

  abstract class UnbuiltError < Error
    CODE = "not-supported"
  end
end
