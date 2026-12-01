module Ctt
  class CLI
    class Writer
      FILE_MODE = File::Permissions.new(0o666)
      PARTIAL   = ".partial"

      SHOWN_FILES = 7

      def initialize(@reporter : Reporter, @workspace : Workspace, @dry : Bool)
      end

      def write(result : Transforming::Result, entries : Array(Exports::ExportEntry)) : Nil
        entries.each_with_index do |entry, at|
          path = entry.path.to_s
          write_file(path, result.export(entry.tree), entry.position) unless @dry
          shown = @workspace.shown(path)
          next @reporter.document.try(&.file(shown)) if @reporter.document
          next if at >= SHOWN_FILES

          paint = @reporter.paint(@reporter.output)
          written = paint.style(@dry ? "would write" : "wrote", :green)
          @reporter.output.puts "#{written} #{paint.link(shown, shown, nil, nil)}"
        end

        more = entries.size - SHOWN_FILES
        @reporter.output.puts "(... #{more} more)" if more > 0 && @reporter.document.nil?
      end

      private def write_file(path : String, json : JSON::Any, at : Position) : Nil
        partial = "#{path}#{PARTIAL}"
        Dir.mkdir_p(File.dirname(path))
        File.open(partial, "w", perm: FILE_MODE) do |file|
          json.to_pretty_json(file)
          file << '\n'
        end

        File.rename(partial, path)
      rescue error : IO::Error
        File.delete?(partial) if partial

        raise WriteFailedError.new(at, @workspace.shown(path), error.os_error.try(&.message) || error.message.to_s)
      end
    end
  end
end
