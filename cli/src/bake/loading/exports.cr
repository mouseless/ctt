module Bake::Loading
  # What the sheets export, and where: the last path per tree wins, relative
  # to the out folder next to the entry sheet.
  class Exports
    OUT_DIR = ".baked"

    getter paths = {} of String => Path

    def initialize(exports : Array(Syntax::Export), folder : Path)
      exports.each { |export| @paths[export.tree] = folder / OUT_DIR / export.path.text }
    end
  end
end
