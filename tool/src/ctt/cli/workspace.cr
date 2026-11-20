module Ctt
  class CLI
    # The folder cttt runs in: where the entry and the search paths resolve,
    # and what output names a file relative to.
    class Workspace
      ENV_LIBS = "CTT_LIB"

      getter cwd : String

      def initialize(@cwd : String)
      end

      # The entry sheet, or a folder holding one, the current folder by
      # default.
      def project(given : String?, libs : Array(String)) : Project
        entry = resolve(given || ".")
        folder = Dir.exists?(entry)
        entry = Project.entry_in(entry) if folder
        unless File.file?(entry)
          raise NoEntryError.new unless given

          raise folder ? NoEntryInFolderError.new(given) : NoSheetError.new(given)
        end

        Project.new(entry, search_paths(libs))
      end

      def shown(path : String) : String
        Loading::Paths.shown(Path[path], Path[@cwd])
      end

      private def search_paths(libs : Array(String)) : Array(Path)
        dirs = libs + (ENV[ENV_LIBS]?.try(&.split(Process::PATH_DELIMITER, remove_empty: true)) || [] of String)

        dirs.map { |dir| Path[resolve(dir)].expand }
      end

      private def resolve(path : String) : String
        Path[path].absolute? ? path : (Path[@cwd] / path).to_s
      end
    end
  end
end
