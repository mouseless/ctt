module Ctt
  class CLI
    class Commands
      STAGE_WRITE = "write"

      def initialize(@reporter : Reporter, @writer : Writer, @workspace : Workspace)
      end

      def run(project : Project, max_depth : Int32) : Int32
        started = Time.instant
        prepared = prepare(project) || return failure
        result = project.run(prepared, max_depth: max_depth)
        return failure unless @reporter.report(result.checks.warnings)

        written = Time.instant
        files = result.files
        @writer.write(files, prepared.out_dir)
        @reporter.timings(project.timings.merge({STAGE_WRITE => Time.instant - written}))

        @reporter.done(EXIT_SUCCESS) do
          @reporter.errors.puts summary(prepared.sheet_count, files.size, Time.instant - started)
        end
      end

      def check(project : Project) : Int32
        started = Time.instant
        prepared = prepare(project, with_tree: false) || return failure
        @reporter.timings(project.timings)

        @reporter.done(EXIT_SUCCESS) do
          paint = @reporter.paint(@reporter.errors)
          checked = paint.style("checked", :green, bold: true)
          took = paint.gray("in #{@reporter.milliseconds(Time.instant - started)}")
          @reporter.errors.puts "#{checked} #{@reporter.count(prepared.sheet_count, "sheet")} #{took}"
        end
      end

      def inspect(
        project : Project,
        question : Diagnostics::Question,
        limit : Int32,
        max_depth : Int32,
      ) : Int32
        prepared = prepare(project) || return failure
        result = project.run(prepared, traced: true, max_depth: max_depth)
        @reporter.timings(project.timings)
        answer = result.inspect(located(question), limit)
        @reporter.document.try(&.answer(answer))

        @reporter.done(EXIT_SUCCESS) do
          @reporter.output.puts Output::AnswerText.new(@reporter.paint(@reporter.output)).render(answer)
        end
      end

      private def located(question : Diagnostics::Question) : Diagnostics::Question
        at = question.location || return question
        return question unless Path[at.file].absolute?

        question.copy_with(selector: at.copy_with(file: @workspace.shown(at.file)).to_s)
      end

      private def prepare(
        project : Project,
        with_tree : Bool = true,
      ) : Prepared?
        prepared = project.prepare(@workspace.cwd, with_tree: with_tree)

        prepared if @reporter.report(prepared.program.warnings)
      end

      private def failure : Int32
        @reporter.done(EXIT_BUILD_ERROR) { }
      end

      private def summary(sheets : Int32, files : Int32, elapsed : Time::Span) : String
        paint = @reporter.paint(@reporter.errors)
        took = "in #{@reporter.milliseconds(elapsed)}"
        if files.zero?
          took += "; nothing exported " \
                  "(#{Parsing::SheetParser::AT_RULE_EXPORT} adds #{Transforming::Result::RULE_KIND_SOURCE})"
        end

        ran = paint.style("ran", :green, bold: true)

        "#{ran} #{@reporter.count(sheets, "sheet")} into #{@reporter.count(files, "file")} #{paint.gray(took)}"
      end
    end
  end
end
