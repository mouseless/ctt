module Ctt
  class CLI
    # Each export's file, or with `--dry`, only what would be written.
    class Writer
      FILE_MODE = File::Permissions.new(0o666)

      def initialize(@reporter : Reporter, @workspace : Workspace, @dry : Bool)
      end

      def write(result : Transforming::Result, entries : Array(Loading::Exports::Entry)) : Nil
        entries.each do |entry|
          path = entry.path.to_s
          write_file(path, result.export(entry.tree).not_nil!.to_pretty_json + "\n", entry.position) unless @dry
          shown = @workspace.shown(path)
          next @reporter.document.try(&.file(shown)) if @reporter.document

          paint = @reporter.paint(@reporter.output)
          written = paint.style(@dry ? "would write" : "wrote", :green)
          @reporter.output.puts "#{written} #{paint.link(shown, shown, nil, nil)}"
        end
      end

      # A failure points at the export naming the file.
      private def write_file(path : String, text : String, at : Position) : Nil
        Dir.mkdir_p(File.dirname(path))
        File.write(path, text, perm: FILE_MODE)
      rescue error : File::Error
        raise WriteFailedError.new(at, @workspace.shown(path), error.os_error.try(&.message) || error.message.to_s)
      end
    end
  end
end
