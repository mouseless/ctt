module Ctt::Exports
  struct SchemaExport
    def files(result : Transforming::Result, errors : Array(Error)) : Array(ExportFile)
      json = Imports::JsonSchema::SchemaWriter.new(tree.tree(result).schema).json

      [ExportFile.new(path.text, json, path.position)]
    end
  end
end
