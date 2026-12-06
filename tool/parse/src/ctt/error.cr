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

    def ranked(rank : Int32) : self
      @diagnostic = @diagnostic.copy_with(rank: rank)

      self
    end
  end
end
