module Ctt
  module ErrorMacros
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
  end

  plain_error Errors, Exception, @errors : Array(Error),
    @warnings : Array(Diagnostics::Diagnostic) = [] of Diagnostics::Diagnostic,
    message: @errors.join('\n', &.message) do
    getter errors : Array(Error)
    getter warnings : Array(Diagnostics::Diagnostic)

    def diagnostics : Array(Diagnostics::Diagnostic)
      Errors.by_line(errors.map(&.diagnostic), warnings)
    end

    def self.by_line(
      errors : Array(Diagnostics::Diagnostic),
      warnings : Array(Diagnostics::Diagnostic),
    ) : Array(Diagnostics::Diagnostic)
      pending = warnings
      merged = [] of Diagnostics::Diagnostic
      errors.each do |error|
        before, pending = pending.partition do |warning|
          warning.file == error.file && {place(warning), warning.rank} < {place(error), error.rank}
        end
        merged.concat(before) << error
      end

      merged + pending
    end

    def self.by_place(warnings : Array(Diagnostics::Diagnostic)) : Array(Diagnostics::Diagnostic)
      by_file = warnings.group_by(&.file).transform_values do |held|
        held.each_with_index.to_a.sort_by { |warning, index| {place(warning), index} }.map(&.[0])
      end

      warnings.map { |warning| by_file[warning.file].shift }
    end

    NODE_LEAD = /\A[a-z][a-z0-9-]* '[^']*'/
    NODE_ON   = / on [a-z][a-z0-9-]* '[^']*'/

    def self.grouped(diagnostics : Array(Diagnostics::Diagnostic)) : Array(Diagnostics::Diagnostic)
      diagnostics.each_with_index.group_by { |diagnostic, index| same(diagnostic, index) }.values.map do |alike|
        alike.first[0].copy_with(more: alike.size - 1)
      end
    end

    private def self.same(diagnostic : Diagnostics::Diagnostic, index : Int32) : Tuple
      return {index} unless diagnostic.line

      place = {diagnostic.file, diagnostic.line, diagnostic.column}
      {diagnostic.code, place, diagnostic.severity, diagnostic.problem.sub(NODE_LEAD, "").gsub(NODE_ON, "")}
    end

    private def self.place(diagnostic : Diagnostics::Diagnostic) : {Int32, Int32}
      {diagnostic.line || 0, diagnostic.column || 0}
    end

    def self.in_order(errors : Array(Error), sheets : Array(String)) : Array(Error)
      files = errors.map(&.diagnostic.file).uniq
      errors.each_with_index.to_a.sort_by! do |error, index|
        diagnostic = error.diagnostic
        sheet = sheets.index(diagnostic.file)

        line, column = place(diagnostic)

        {sheet ? 1 : 0, sheet || files.index(diagnostic.file) || 0, line, column, index}
      end.map(&.[0])
    end

    def self.fail(
      errors : Array(Error),
      warnings = [] of Diagnostics::Diagnostic,
    ) : Nil
      raise errors.first if errors.size == 1 && warnings.empty?
      raise Errors.new(errors, warnings) unless errors.empty?
    end
  end
end
