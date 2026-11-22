module Ctt::Loading
  # A path in a sheet: relative to the sheet when it starts with ./, ../ or /,
  # otherwise looked up in the search paths, in order.
  module Paths
    RELATIVE = {"./", "../", "/"}
    ANY      = "*"
    # Any depth below a folder.
    DEEP = "**"

    # Where the path could be, first choice first.
    def self.candidates(text : String, folder : Path, libs : Array(Path)) : Array(Path)
      return [Path[text].expand] if Path[text].absolute?
      return [(folder / text).expand] if relative?(text)

      libs.map { |dir| (dir / text).expand }
    end

    private def self.resolve(text : String, folder : Path, libs : Array(Path)) : Path?
      candidates(text, folder, libs).find { |path| File.exists?(path) }
    end

    # The file the path names, nil when there's none, a folder included.
    def self.file(text : String, folder : Path, libs : Array(Path)) : Path?
      resolve(text, folder, libs).try { |path| path if File.file?(path) }
    end

    # A file as messages and output name it: relative to `base`, with `/`.
    def self.shown(path : Path, base : Path) : String
      path.relative_to(base).to_posix.to_s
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

    def self.glob?(text : String) : Bool
      text.includes?(ANY)
    end

    # Its wildcards, `*` and `**` each one.
    def self.wildcards(text : String) : Int32
      text.gsub(DEEP, ANY).count(ANY)
    end

    # What each wildcard of `pattern`, a path a glob reads, matched in `file`,
    # in order: `*` within a folder, `**` across folders, its `/` kept, `""`
    # when it matched none.
    def self.captures(pattern : Path, file : Path) : Array(String)
      found = capturing(pattern.to_posix.to_s).match(file.to_posix.to_s) || return [] of String

      (1...found.size).map { |group| found[group]? || "" }
    end

    private def self.capturing(pattern : String) : Regex
      regex = String.build do |io|
        io << "\\A"
        index = 0
        while index < pattern.size
          if pattern[index..].starts_with?("#{DEEP}/")
            io << "(?:(.*)/)?"
            index += DEEP.size + 1
          elsif pattern[index..].starts_with?(DEEP)
            io << "(.*)"
            index += DEEP.size
          elsif pattern[index] == '*'
            io << "([^/]*)"
            index += 1
          else
            io << Regex.escape(pattern[index].to_s)
            index += 1
          end
        end

        io << "\\z"
      end

      Regex.new(regex)
    end

    def self.relative?(text : String) : Bool
      RELATIVE.any? { |prefix| text.starts_with?(prefix) }
    end
  end
end
