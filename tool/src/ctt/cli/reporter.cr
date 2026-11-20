module Ctt
  class CLI
    # What a run prints: to the output and error streams, styled for a
    # terminal, or gathered in one document for `--format`.
    class Reporter
      ENV_LINK_FORMAT = "CTT_HYPERLINK"
      ENV_NO_COLOR    = "NO_COLOR"

      getter output : IO
      getter errors : IO
      property document : Output::Document?

      def initialize(@output : IO, @errors : IO, @options : Options, @cwd : String)
      end

      def paint(io : IO) : Output::Paint
        enabled = case @options.color
                  when Options::COLOR_ALWAYS then true
                  when Options::COLOR_NEVER  then false
                  else                            io.tty? && ENV["TERM"]? != "dumb" && !ENV.has_key?(ENV_NO_COLOR)
                  end

        Output::Paint.new(enabled, Path[@cwd], ENV[ENV_LINK_FORMAT]? || Output::Paint::DEFAULT_LINK)
      end

      # The document with `code`, or, printing text, the text the block
      # prints.
      def done(code : Int32, & : -> Nil) : Int32
        @document.try { |document| return finish(document, code) }
        yield

        code
      end

      def failed(errors : Array(Error)) : Int32
        if document = @document
          errors.each { |error| document.diagnostic(error.diagnostic) }

          return finish(document, EXIT_BUILD_ERROR)
        end

        paint = paint(@errors)

        fail(errors.join('\n') { |error| Output::DiagnosticText.render(error.diagnostic, paint) })
      end

      # In prod warnings are errors, and the run stops.
      def report(warnings : Array(Diagnostics::Diagnostic)) : Bool
        warnings.each do |warning|
          shown = @options.prod? ? warning.copy_with(severity: Diagnostics::Diagnostic::ERROR) : warning
          next @document.try(&.diagnostic(shown)) if @document

          @errors.puts Output::DiagnosticText.render(shown, paint(@errors))
        end

        !@options.prod? || warnings.empty?
      end

      # "parse 0.4 ms, prepare 0.3 ms, run 0.1 ms, write 0.2 ms"
      def timings(stages : Hash(String, Time::Span)) : Nil
        return unless @options.timings?

        @errors.puts paint(@errors).gray(stages.join(", ") { |stage, span| "#{stage} #{milliseconds(span)}" })
      end

      def milliseconds(span : Time::Span) : String
        "#{"%.1f" % span.total_milliseconds} ms"
      end

      def count(number : Int32, noun : String) : String
        "#{number} #{noun}#{number == 1 ? "" : "s"}"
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
        @output.puts @options.format == Options::FORMAT_YAML ? Output::Yaml.render(data) : data.to_json

        code
      end
    end
  end
end
