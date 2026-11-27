require "spec"
require "../src/ctt_parse"

LANG   = Path[__DIR__].parent.parent.parent / "lang"
SHEETS = Dir.glob((LANG / "**" / "*.ctts").to_posix.to_s).sort

describe "Parse" do
  SHEETS.each do |path|
    name = Path[path].relative_to(LANG).to_posix.to_s

    it "parses #{name}, every diagnostic naming it" do
      sheet, errors = Ctt::Parsing::Parser.new(File.read(path), name).parse_all

      diagnostics = sheet.warnings + errors.map(&.diagnostic)

      diagnostics.map(&.file).uniq.should eq(diagnostics.empty? ? [] of String : [name])
    end
  end
end
