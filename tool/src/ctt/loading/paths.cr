module Ctt::Loading
  # A path in a sheet: relative to the sheet when it starts with ./, ../ or /,
  # otherwise looked up in the search paths, in order.
  module Paths
    RELATIVE = {"./", "../", "/"}
    # What makes a path a glob.
    ANY = "*"
    # Any depth below a folder.
    DEEP = "**"

    # Where the path could be, first choice first.
    def self.candidates(text : String, folder : Path, libs : Array(Path)) : Array(Path)
      return [Path[text].expand] if Path[text].absolute?
      return [(folder / text).expand] if relative?(text)

      libs.map { |dir| (dir / text).expand }
    end

    def self.resolve(text : String, folder : Path, libs : Array(Path)) : Path?
      candidates(text, folder, libs).find { |path| File.exists?(path) }
    end

    # Every file a glob matches, in path order, from the first place it
    # matches anything.
    def self.glob(text : String, folder : Path, libs : Array(Path)) : Array(Path)
      # A trailing `**` is every file at any depth below, as `**/*` is.
      text = "#{text}/*" if text.ends_with?(DEEP)
      candidates(text, folder, libs).each do |pattern|
        # Files only: `**` also matches the folders below. A glob reads `\` as
        # an escape, so a Windows path goes in with `/`.
        matches = Dir.glob(pattern.to_posix.to_s).select { |match| File.file?(match) }.sort!
        return matches.map { |match| Path[match] } unless matches.empty?
      end

      [] of Path
    end

    # Whether a path is a glob, naming any number of files.
    def self.glob?(text : String) : Bool
      text.includes?(ANY)
    end

    def self.relative?(text : String) : Bool
      RELATIVE.any? { |prefix| text.starts_with?(prefix) }
    end
  end
end
