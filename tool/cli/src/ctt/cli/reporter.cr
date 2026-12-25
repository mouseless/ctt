module Ctt
  class CLI
    class Reporter
      ENV_LINK_FORMAT = "CTT_HYPERLINK"
      ENV_NO_COLOR    = "NO_COLOR"

      getter output : IO
      getter errors : IO
      property document : Output::Document?
      property entry : String?

      def initialize(@output : IO, @errors : IO, @options : Options, @cwd : String)
      end

      def paint(io : IO) : Output::Paint
        enabled = case @options.color
                  when Options::COLOR_ALWAYS then true
                  when Options::COLOR_NEVER  then false
                  else                            io.tty? && ENV["TERM"]? != "dumb" && !ENV.has_key?(ENV_NO_COLOR)
                  end

        Output::Paint.new(enabled, Path[@cwd], ENV[ENV_LINK_FORMAT]? || Output::Paint::LINK_DEFAULT)
      end

      def done(code : Int32, & : -> Nil) : Int32
        @document.try { |document| return finish(document, code) }
        yield

        code
      end

      def failed(errors : Array(Error)) : Int32
        if document = @document
          shown_errors(errors).each { |diagnostic| document.diagnostic(diagnostic) }

          return finish(document, EXIT_BUILD_ERROR)
        end

        paint = paint(@errors)

        fail(shown_errors(errors).join('\n') { |diagnostic| Output::DiagnosticText.new(diagnostic, paint).to_s })
      end

      def failed(failure : Errors) : Int32
        warnings = failure.warnings.map { |warning| shown(warning) }
        diagnostics = grouped(Errors.by_line(failure.errors.map { |error| entered(error.diagnostic) }, warnings))
        if document = @document
          diagnostics.each { |diagnostic| document.diagnostic(diagnostic) }

          return finish(document, EXIT_BUILD_ERROR)
        end

        paint = paint(@errors)

        fail(diagnostics.join('\n') { |diagnostic| Output::DiagnosticText.new(diagnostic, paint).to_s })
      end

      def report(warnings : Array(Diagnostics::Diagnostic)) : Bool
        paint = paint(@errors)
        grouped(warnings.map { |warning| shown(warning) }).each do |shown|
          next @document.try(&.diagnostic(shown)) if @document

          @errors.puts Output::DiagnosticText.new(shown, paint)
        end

        !@options.prod? || warnings.empty?
      end

      private def shown_errors(errors : Array(Error)) : Array(Diagnostics::Diagnostic)
        grouped(errors.map { |error| entered(error.diagnostic) })
      end

      private def grouped(diagnostics : Array(Diagnostics::Diagnostic)) : Array(Diagnostics::Diagnostic)
        @options.group_diagnostics? ? Errors.grouped(diagnostics) : diagnostics
      end

      private def shown(warning : Diagnostics::Diagnostic) : Diagnostics::Diagnostic
        warning = entered(warning)
        @options.prod? ? warning.copy_with(severity: Diagnostics::Diagnostic::SEVERITY_ERROR) : warning
      end

      private def entered(diagnostic : Diagnostics::Diagnostic) : Diagnostics::Diagnostic
        entry, libs = @entry, @options.libs
        return diagnostic unless entry || !libs.empty?

        hint = case found = diagnostic.hint
               when Diagnostics::Question      then found.copy_with(entry: entry, libs: libs)
               when Diagnostics::RaiseMaxDepth then found.copy_with(entry: entry, libs: libs)
               else                                 found
               end

        diagnostic.copy_with(hint: hint)
      end

      def timings(stages : Hash(String, Time::Span)) : Nil
        return unless @options.timings?

        @errors.puts paint(@errors).gray(stages.join(", ") { |stage, span| "#{stage} #{milliseconds(span)}" })
      end

      def milliseconds(span : Time::Span) : String
        "#{"%.1f" % span.total_milliseconds} ms"
      end

      def count(number : Int32, noun : String) : String
        noun.wording.counted(number)
      end

      def usage(message : String?) : Int32
        @errors.puts message
        @errors.puts @options.parser unless @options.for_agent?

        EXIT_USAGE_ERROR
      end

      def fail(message : String?) : Int32
        @errors.puts message

        EXIT_BUILD_ERROR
      end

      private def finish(document : Output::Document, code : Int32) : Int32
        data = JSON.parse(document.to_json)
        data = Output::Document.lean(data) if @options.for_agent?
        @output.puts @options.format == Options::FORMAT_YAML ? Output::YamlText.new(data).to_s : data.to_json

        code
      end
    end
  end
end
