require "../diagnostics/errors"

module Ctt::Declarations
  include ErrorMacros

  sheet_error UnquotedTextError, text : String, on : String = "",
    message: "expected a value#{on}, found '#{text}'; #{UnquotedTextError.hint(text)}" do
    NULL = "null"

    def self.hint(text : String) : String
      return "JSON's null is #{Syntax::Value::WORD_JSON}(#{NULL})" if text == NULL

      "quote text, as in \"#{text}\""
    end
  end
end
