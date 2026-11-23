module Ctt::Loading
  class Exports
    record Entry, tree : String, path : Path, position : Position

    getter entries : Array(Entry)

    def initialize(exports : Array(Syntax::Export), out_dir : Path)
      by_path = {} of Path => Entry
      exports.each do |export|
        path = out_dir / export.path.text
        by_path[path] = Entry.new(export.tree, path, export.path.position)
      end

      @entries = by_path.values
    end
  end
end
