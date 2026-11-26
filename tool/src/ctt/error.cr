module Ctt
  module ErrorMacros
    macro sheet_error(
      name, *params, message,
      hint = nil,
      &block
    )
      {% base = name.is_a?(Call) ? name.args.first : "::Ctt::Diagnostics::SheetError".id %}
      {% type = name.is_a?(Call) ? name.receiver : name %}
      class {{type}} < {{base}}
        {% unless name.is_a?(Call) %}::Ctt::ErrorMacros.error_code({{type}}){% end %}

        def initialize(position : ::Ctt::Position{% for param in params %}, {{param}}{% end %})
          super(position, {{message}}, {{hint}}, CODE)
        end

        {% if block %}{{block.body}}{% end %}
      end
    end

    macro located_error(
      name, *params, message,
      hint = nil,
      &block
    )
      {% base = name.is_a?(Call) ? name.args.first : "::Ctt::Error".id %}
      {% type = name.is_a?(Call) ? name.receiver : name %}
      class {{type}} < {{base}}
        {% unless name.is_a?(Call) %}::Ctt::ErrorMacros.error_code({{type}}){% end %}

        def initialize(at : ::Ctt::Position | String{% for param in params %}, {{param}}{% end %})
          {% if name.is_a?(Call) %}
            @diagnostic = ::Ctt::Diagnostics::Diagnostic.error(at, {{message}}, {{hint}}, CODE)
            @message = @diagnostic.to_s
          {% else %}
            super(::Ctt::Diagnostics::Diagnostic.error(at, {{message}}, {{hint}}, CODE))
          {% end %}
        end

        {% if block %}{{block.body}}{% end %}
      end
    end

    macro error_code(type)
      CODE = {{type.stringify.split("::").last.underscore.gsub(/_/, "-").gsub(/-error$/, "")}}
    end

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

  plain_error Error, Exception, @diagnostic : Diagnostics::Diagnostic, message: @diagnostic.to_s do
    getter diagnostic : Diagnostics::Diagnostic
  end

  plain_error Errors, Exception, @errors : Array(Error),
    @warnings : Array(Diagnostics::Diagnostic) = [] of Diagnostics::Diagnostic,
    message: @errors.join('\n', &.message) do
    getter errors : Array(Error)
    getter warnings : Array(Diagnostics::Diagnostic)

    def self.fail(
      errors : Array(Error),
      warnings = [] of Diagnostics::Diagnostic,
    ) : Nil
      raise errors.first if errors.size == 1 && warnings.empty?
      raise Errors.new(errors, warnings) unless errors.empty?
    end
  end
end
