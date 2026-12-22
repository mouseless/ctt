module Ctt::Parsing
  module OutPath
    def self.problem(text : String, at : Position) : InvalidExportPathError?
      parts = text.split('/')
      return ExportPathOutsideError.new(at, text) if text.starts_with?('/') || parts.includes?("..")
      return ExportPathDotError.new(at, text, parts.first == ".") if parts.includes?(".")
      return ExportPathGlobError.new(at, text) if Sheets::SheetPath.glob?(text)
      return ExportPathFileError.new(at, text) if parts.last.empty?

      ExportPathEmptyPartError.new(at, text) if parts.includes?("")
    end
  end
end
