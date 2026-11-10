module Bake
  # The macros every error is defined with, one line each, in its folder's
  # `errors.cr`; `include ErrorMacros` in a namespace makes them callable
  # there. The message is any expression of the params, and an optional
  # `do ... end` body goes into the class, for a constant or a helper.
  #
  # An error's code, its section in errors.md, is its name in kebab case
  # without the last `Error`: `MissingFileError` is `missing-file`. Errors
  # sharing a code extend the base class that states it:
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
      class {{type}} < {{base}}
        {% unless name.is_a?(Call) %}::Bake::ErrorMacros.error_code({{type}}){% end %}

        def initialize(position : ::Bake::Position{% for param in params %}, {{param}}{% end %})
          super(position, {{message}}, {{hint}}, CODE)
        end

        {% if block %}{{block.body}}{% end %}
      end
    end

    # An error at a sheet position, or at a file when there is none:
    #
    #   located_error WriteFailedError, path : String, reason : String, message: "can't write '#{path}': #{reason}"
    #   raise WriteFailedError.new(".baked/source.json", ".baked/source.json", "Permission denied")
    #
    # A base after `<` shares its code, as `sheet_error`'s does.
    macro located_error(name, *params, message, hint = nil, &block)
      {% base = name.is_a?(Call) ? name.args.first : "::Bake::Error".id %}
      {% type = name.is_a?(Call) ? name.receiver : name %}
      class {{type}} < {{base}}
        {% unless name.is_a?(Call) %}::Bake::ErrorMacros.error_code({{type}}){% end %}

        def initialize(at : ::Bake::Position | String{% for param in params %}, {{param}}{% end %})
          {% if name.is_a?(Call) %}
            # The base's own `initialize` takes its params, not a diagnostic.
            @diagnostic = ::Bake::Diagnostics::Diagnostic.error(at, {{message}}, {{hint}}, CODE)
            @message = @diagnostic.to_s
          {% else %}
            super(::Bake::Diagnostics::Diagnostic.error(at, {{message}}, {{hint}}, CODE))
          {% end %}
        end

        {% if block %}{{block.body}}{% end %}
      end
    end

    # `CODE`, from the name.
    macro error_code(type)
      CODE = {{type.stringify.split("::").last.underscore.gsub(/_/, "-").gsub(/-error$/, "")}}
    end

    # An error with no location, on another base:
    #
    #   plain_error AmbiguousReferenceError, ArgumentError, id : String, count : Int32,
    #     message: "'#{id}' names #{count} members"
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

    # Ends a stage that collected any: one raises as is, more as one
    # `Errors`.
    def self.fail(errors : Array(Error)) : Nil
      raise errors.first if errors.size == 1
      raise Errors.new(errors) unless errors.empty?
    end
  end
end
