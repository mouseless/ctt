module Bake
  # The macros every error is defined with, one line each, in its folder's
  # `errors.cr`; `include ErrorMacros` in a namespace makes them callable
  # there. The message is any expression of the params, and an optional
  # `do ... end` body goes into the class, for a constant or a helper.
  module ErrorMacros
    # An error at a sheet position, which comes first:
    #
    #   sheet_error PastBoundsError, word : String, message: "'#{word}' is past the slot's bounds"
    #   raise PastBoundsError.new(position, "max+11")
    macro sheet_error(name, *params, message, hint = nil, &block)
      class {{name}} < ::Bake::Diagnostics::SheetError
        def initialize(position : ::Bake::Position{% for param in params %}, {{param}}{% end %})
          super(position, {{message}}, {{hint}})
        end

        {% if block %}{{block.body}}{% end %}
      end
    end

    # An error at a sheet position, or at a file when there is none:
    #
    #   located_error WriteError, reason : String, message: "can't write the file: #{reason}"
    #   raise WriteError.new("obj/model.json", "Permission denied")
    macro located_error(name, *params, message, hint = nil, &block)
      class {{name}} < ::Bake::Error
        def initialize(at : ::Bake::Position | String{% for param in params %}, {{param}}{% end %})
          super(::Bake::Diagnostics::Diagnostic.error(at, {{message}}, {{hint}}))
        end

        {% if block %}{{block.body}}{% end %}
      end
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
