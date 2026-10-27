module Bake
  module SheetFiles
    EXTENSION = ".bake"

    def self.read(sources : Array(String), relative_to : String = Dir.current) : Hash(String, String)
      base = Path[relative_to].expand

      sources.flat_map { |source| paths_for(source) }
        .map { |path| Path[path].expand }
        .uniq
        .sort_by { |path| display_path(path, base) }
        .to_h { |path| {display_path(path, base), File.read(path)} }
    end

    private def self.paths_for(source : String) : Array(String)
      return Dir.glob(File.join(source, "**", "*#{EXTENSION}")) if File.directory?(source)
      return [source] if File.file?(source)

      matches = Dir.glob(source)
      raise ArgumentError.new("No sheets match '#{source}'") if matches.empty?

      matches
    end

    private def self.display_path(path : Path, base : Path) : String
      path.relative_to(base).to_posix.to_s
    end
  end
end
