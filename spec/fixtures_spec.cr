require "./spec_helper"

SPECS_ROOT       = Path[__DIR__].parent / "specs"
IGNORED_FIXTURES = Set(String).new

def case_dirs : Array(Path)
  Dir.glob((SPECS_ROOT / "**" / "rules").to_s)
    .map { |rules| Path[rules].parent }
    .sort!
end

def case_name(dir : Path) : String
  dir.relative_to(SPECS_ROOT).to_posix.to_s
end

def error_case?(dir : Path) : Bool
  File.exists?(dir / "error")
end

def sheets_in(dir : Path) : Hash(String, String)
  Bake::SheetFiles.read([(dir / "rules").to_s], relative_to: dir.to_s)
end

def model_in(dir : Path) : JSON::Any
  path = dir / "model.json"

  JSON.parse(File.exists?(path) ? File.read(path) : "{}")
end

def expected_files(dir : Path) : Hash(String, JSON::Any)
  out_dir = dir / "out"

  Dir.glob((out_dir / "**" / "*").to_s)
    .select { |path| File.file?(path) }
    .to_h { |path| {Path[path].relative_to(out_dir).to_posix.to_s, JSON.parse(File.read(path))} }
end

def emit_for(expected : Hash(String, JSON::Any)) : Set(String)
  Bake::OPT_IN_FILES.select { |_, file| expected.has_key?(file) }.keys.to_set
end

def fixture(dir : Path, &block : Path ->)
  name = case_name(dir)

  if IGNORED_FIXTURES.includes?(name)
    pending(name) { }
  else
    it(name) { block.call(dir) }
  end
end

describe "Fixtures" do
  case_dirs.reject { |dir| error_case?(dir) }.each do |dir|
    fixture(dir) do
      sheets = sheets_in(dir)
      model = model_in(dir)
      expected = expected_files(dir)

      actual = Bake.bake(sheets, model, emit_for(expected))

      actual.should eq(expected)
    end
  end

  case_dirs.select { |dir| error_case?(dir) }.each do |dir|
    fixture(dir) do
      sheets = sheets_in(dir)
      model = model_in(dir)
      expected = File.read(dir / "error").chomp

      actual = expect_raises(Bake::SheetError) { Bake.bake(sheets, model) }

      actual.message.should eq(expected)
    end
  end
end
