module Bake
  # The macros every error is defined with, one line each, in its folder's
  # `errors.cr`; `include ErrorMacros` in a namespace makes them callable
  # there. The message is any expression of the params, and an optional
  # `do ... end` body goes into the class, for a constant or a helper.
  #
  # An error's code, its section in errors.md, is its name in kebab case
  # without the last `Error`: `MissingFileError` is `missing-file`. A class
  # can state its own code, right after its name, and errors sharing one
  # extend the class that states it:
  #
  #   sheet_error ExpectedError < SyntaxError, expected : String, ...
  module ErrorMacros
    # An error at a sheet position, which comes first:
    #
    #   sheet_error PastBoundsError, word : String, message: "'#{word}' is past the slot's bounds"
    #   raise PastBoundsError.new(position, "max+11")
    macro sheet_error(name, *params, message, hint = nil, &block)
      {% base = name.is_a?(Call) ? name.args.first : "::Bake::Diagnostics::SheetError".id %}
      {% type = name.is_a?(Call) ? name.receiver : name %}
      {% code = params.first.is_a?(TypeDeclaration) ? nil : params.first %}
      class {{type}} < {{base}}
        {% unless name.is_a?(Call) %}::Bake::ErrorMacros.error_code({{type}}, {{code}}){% end %}

        def initialize(position : ::Bake::Position{% for field in (code ? params[1..] : params) %}, {{field}}{% end %})
          super(position, {{message}}, {{hint}}, CODE)
        end

        {% if block %}{{block.body}}{% end %}
      end
    end

    # An error at a sheet position, or at a file when there is none:
    #
    #   located_error WriteError, reason : String, message: "can't write the file: #{reason}"
    #   raise WriteError.new(".baked/source.json", "Permission denied")
    macro located_error(name, *params, message, hint = nil, &block)
      {% code = params.first.is_a?(TypeDeclaration) ? nil : params.first %}
      class {{name}} < ::Bake::Error
        ::Bake::ErrorMacros.error_code({{name}}, {{code}})

        def initialize(at : ::Bake::Position | String{% for field in (code ? params[1..] : params) %}, {{field}}{% end %})
          super(::Bake::Diagnostics::Diagnostic.error(at, {{message}}, {{hint}}, CODE))
        end

        {% if block %}{{block.body}}{% end %}
      end
    end

    # `CODE`, as stated or from the name.
    macro error_code(type, code)
      CODE = {{code || type.stringify.split("::").last.underscore.gsub(/_/, "-").gsub(/-error$/, "")}}
    end

    # An error with no location, on another base:
    #
    #   plain_error UnnamedMemberError, ArgumentError, kind : String, message: "every #{kind} needs a name"
    macro plain_error(name, base, *params, message, &block)
      class {{name}} < {{base}}
        def initialize({{params.splat}})
          super({{message}})
        end

        {% if block %}{{block.body}}{% end %}
      end
    end
  end

  include ErrorMacros

  # Every bake error carries a diagnostic: where, how bad, and what. For a
  # base, `message:` is what its parent takes; `Exception` takes text.
  plain_error Error, Exception, @diagnostic : Diagnostics::Diagnostic, message: @diagnostic.to_s do
    getter diagnostic : Diagnostics::Diagnostic
  end

  # Every error a stage collected, when there is more than one.
  plain_error Errors, Exception, @errors : Array(Error), message: @errors.join('\n', &.message) do
    getter errors : Array(Error)
  end
end
