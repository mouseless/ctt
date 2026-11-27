module Ctt
  class Project
    ENTRY = "main.ctts"

    STAGE_PARSE   = "parse"
    STAGE_PREPARE = "prepare"

    def self.entry_in(folder : String) : String
      File.join(folder, ENTRY)
    end

    getter entry : String
    getter libs : Array(Path)
    getter timings = {} of String => Time::Span

    def initialize(
      @entry : String,
      @libs : Array(Path) = [] of Path,
    )
    end

    def prepare(
      relative_to : String = Dir.current,
      with_tree : Bool = true,
    ) : Prepared
      Prepare.new(self, relative_to, with_tree).execute
    end
  end
end
