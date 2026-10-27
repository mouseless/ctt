require "./spec_helper"

SPECS_ROOT       = Path[__DIR__].parent / "specs"
SHEET_SUFFIX     = ".bake"
MODEL_SUFFIX     = ".model.json"
BAKED_SUFFIX     = ".baked.json"
ERROR_SUFFIX     = ".error"
IGNORED_FIXTURES = Set(String).new

def case_bases(suffix : String) : Array(String)
  Dir.glob((SPECS_ROOT / "**" / "*#{suffix}").to_s)
    .map(&.rchop(suffix))
    .sort!
end

def fixture_name(base : String) : String
  Path[base].relative_to(SPECS_ROOT).to_posix.to_s
end

def leading_number(file_name : String) : String
  file_name[/\A\d*/]
end

def sheet_for(base : String) : String
  group = leading_number(File.basename(base))
  sheets = Dir.glob((Path[base].parent / "*#{SHEET_SUFFIX}").to_s)
    .select { |path| leading_number(File.basename(path)) == group }
  path = sheets.size == 1 ? sheets.first : raise "Expected one #{SHEET_SUFFIX} starting with '#{group}' for fixture '#{fixture_name(base)}', found #{sheets.size}."

  File.read(path)
end

def model_for(base : String) : JSON::Any
  path = base + MODEL_SUFFIX

  JSON.parse(File.exists?(path) ? File.read(path) : "{}")
end

def fixture(base : String, &block : String ->)
  name = fixture_name(base)

  if IGNORED_FIXTURES.includes?(name)
    pending(name) { }
  else
    it(name) { block.call(base) }
  end
end

describe "Fixtures" do
  case_bases(BAKED_SUFFIX).each do |base|
    fixture(base) do
      sheet = sheet_for(base)
      model = model_for(base)
      expected = JSON.parse(File.read(base + BAKED_SUFFIX))

      actual = Bake.bake(sheet, model)

      actual.should eq(expected)
    end
  end

  case_bases(ERROR_SUFFIX).each do |base|
    fixture(base) do
      sheet = sheet_for(base)
      model = model_for(base)
      expected = File.read(base + ERROR_SUFFIX).chomp

      actual = expect_raises(Bake::SheetError) { Bake.bake(sheet, model) }

      actual.message.should eq(expected)
    end
  end
end
