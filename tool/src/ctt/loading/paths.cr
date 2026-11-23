module Ctt::Loading
  module Paths
    RELATIVE = {"./", "../", "/"}
    ANY      = "*"
    DEEP     = "**"

    def self.candidates(text : String, folder : Path, libs : Array(Path)) : Array(Path)
      return [Path[text].expand] if Path[text].absolute?
      return [(folder / text).expand] if relative?(text)

      libs.map { |dir| (dir / text).expand }
    end

    private def self.resolve(text : String, folder : Path, libs : Array(Path)) : Path?
      candidates(text, folder, libs).find { |path| File.exists?(path) }
    end

    def self.file(text : String, folder : Path, libs : Array(Path)) : Path?
      resolve(text, folder, libs).try { |path| path if File.file?(path) }
    end

    def self.shown(path : Path, base : Path) : String
      path.relative_to(base).to_posix.to_s
    end

    def self.glob(text : String, folder : Path, libs : Array(Path)) : Array(Path)
      text = "#{text}/*" if text.ends_with?(DEEP)
      candidates(text, folder, libs).each do |pattern|
        matches = Dir.glob(pattern.to_posix.to_s).select { |match| File.file?(match) }.sort!
        return matches.map { |match| Path[match] } unless matches.empty?
      end

      [] of Path
    end

    def self.glob?(text : String) : Bool
      text.includes?(ANY)
    end

    def self.wildcards(text : String) : Int32
      text.gsub(DEEP, ANY).count(ANY)
    end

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
