module Ctt::Exports
  record ExportEntry, tree : Syntax::TreeName, path : Path, position : Position do
    def self.all(exports : Array(Syntax::Export), out_dir : Path) : Array(ExportEntry)
      by_path = {} of Path => ExportEntry
      exports.each do |export|
        path = out_dir / export.path.text
        by_path[path] = ExportEntry.new(export.tree, path, export.path.position)
      end

      by_path.values
    end
  end
end
