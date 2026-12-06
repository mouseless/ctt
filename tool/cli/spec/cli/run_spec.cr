require "../spec_helper"

describe "cttt run" do
  it "runs with the run command, as with none" do
    cwd = project_from("13-export/001-export-tree")

    actual = cli(["run"], cwd)

    actual.code.should eq(0)
    actual.output.should eq("wrote .ctt/source.json\nwrote .ctt/target.json\n")
  end

  it "runs the entry sheet given before the command" do
    cwd = project_from("13-export/001-export-tree")

    actual = cli(["main.ctts", "run"], cwd)

    actual.code.should eq(0)
    actual.output.should eq("wrote .ctt/source.json\nwrote .ctt/target.json\n")
  end

  it "writes nothing with --dry, saying what it would write" do
    cwd = project_from("13-export/001-export-tree")

    actual = cli(["run", "--dry"], cwd)

    actual.code.should eq(0)
    actual.output.should eq("would write .ctt/source.json\nwould write .ctt/target.json\n")
    File.exists?(cwd / ".ctt").should be_false
  end

  it "fails with --dry as without it" do
    cwd = CLI_FIXTURES / "16-config" / "901-unknown-setting"

    actual = cli(["run", "--dry"], cwd)

    actual.code.should eq(1)
    actual.output.should eq("")
    actual.errors.should eq(
      "main.ctts:4:3: error: unknown setting 'out-dri'; did you mean 'out-dir'? [unknown-name]\n" \
      "4 |   out-dri: \"./out\";\n" \
      "  |   ^\n",
    )
  end

  it "fails on a warning with --dry and --mode prod" do
    cwd = project_from("14-layer/008-missing-index-entry")

    actual = cli(["run", "--dry", "--mode", "prod"], cwd)

    actual.code.should eq(1)
    actual.errors.should eq(
      "main.ctts:11:26: error: no tier 'dervied', so 'audit' goes last; " \
      "did you mean 'derived'? [missing-index-entry]\n" \
      "11 |     audit { index: after(dervied); }\n" \
      "   |                          ^\n",
    )
  end

  it "says dry in the JSON document" do
    cwd = project_from("13-export/001-export-tree")

    actual = cli(["--format", "json", "--dry"], cwd)

    JSON.parse(actual.output)["dry"].should eq(JSON::Any.new(true))
    File.exists?(cwd / ".ctt").should be_false
  end

  it "writes each export to its path in out-dir, .ctt next to the entry sheet, from any sheet" do
    cwd = project_from("13-export/001-export-tree")

    actual = cli([] of String, cwd)

    actual.output.should eq("wrote .ctt/source.json\nwrote .ctt/target.json\n")
    File.exists?(cwd / ".ctt" / "source.json").should be_true
  end

  it "writes into the out-dir @config sets, relative to its sheet" do
    cwd = project_from("13-export/001-export-tree")
    File.write(
      cwd / "sheets" / "exports.ctts",
      "@config { out-dir: \"../out\"; }\n\n@export target tree \"target.json\";\n",
    )

    actual = cli([] of String, cwd)

    actual.output.should eq("wrote out/target.json\n")
    File.exists?(cwd / "out" / "target.json").should be_true
  end

  it "writes a file two exports name once" do
    cwd = project_from("13-export/001-export-tree")
    File.write(cwd / "main.ctts", File.read(cwd / "main.ctts") + "\n@export source tree \"source.json\";\n")

    actual = cli([] of String, cwd)

    actual.output.should eq("wrote .ctt/source.json\nwrote .ctt/target.json\n")
  end

  it "lists the first 7 files it writes, then how many more" do
    exports = (1..9).join { |number| "@export source tree \"#{number}.json\";\n" }
    cwd = project_with("@source schema {\n  parents: parent*;\n  parent { id: string; }\n}\n\n#{exports}")

    actual = cli(["--dry"], cwd)

    actual.output.should eq((1..7).join { |number| "would write .ctt/#{number}.json\n" } + "(... 2 more)\n")
  end

  it "lists every file it writes in the JSON document" do
    exports = (1..9).join { |number| "@export source tree \"#{number}.json\";\n" }
    cwd = project_with("@source schema {\n  parents: parent*;\n  parent { id: string; }\n}\n\n#{exports}")

    actual = cli(["--format", "json"], cwd)

    JSON.parse(actual.output)["files"].as_a.size.should eq(9)
  end

  it "writes the tree read last of two exports naming one file, a source and a target one" do
    cwd = project_from("13-export/001-export-tree")
    File.write(cwd / "main.ctts", File.read(cwd / "main.ctts") + "\n@export target tree \"source.json\";\n")

    actual = cli([] of String, cwd)

    actual.output.should eq("wrote .ctt/source.json\nwrote .ctt/target.json\n")
    JSON.parse(File.read(cwd / ".ctt" / "source.json")).should eq(JSON.parse(%({"outers": [{"flag": true, "inners": []}]})))
  end

  {% unless flag?(:win32) %}
    it "creates files the group can write, so people sharing a project can rerun it" do
      cwd = project_from("13-export/001-export-tree")
      umask = LibC.umask(0o002)

      begin
        cli([] of String, cwd)
      ensure
        LibC.umask(umask)
      end

      actual = File.info(cwd / ".ctt" / "target.json").permissions
      actual.includes?(File::Permissions::GroupWrite).should be_true
    end
  {% end %}

  it "reports a file it can't write at its export, instead of crashing" do
    cwd = project_from("13-export/001-export-tree")
    Dir.mkdir_p(cwd / ".ctt" / "source.json")

    actual = cli([] of String, cwd)

    actual.code.should eq(1)
    actual.errors.should start_with("sheets/exports.ctts:1:21: error: can't write '.ctt/source.json': ")
    actual.errors.lines.first.should end_with(" [write-failed]")
  end

  it "summarizes a run on stderr" do
    cwd = project_from("13-export/001-export-tree")

    actual = cli([] of String, cwd)

    actual.errors.should match(/\Aran 2 sheets into 2 files in \d+\.\d ms\n\z/)
  end

  it "prints each stage's time with --timings" do
    cwd = project_from("13-export/001-export-tree")

    actual = cli(["--timings"], cwd)

    actual.errors.lines.first.should match(/\Aparse \d+\.\d ms, prepare \d+\.\d ms, run \d+\.\d ms, write \d+\.\d ms\z/)
  end

  it "styles a successful run on a terminal" do
    cwd = project_from("13-export/001-export-tree")

    actual = cli(["--color", "always"], cwd)

    actual.output.should eq(styled("[green]wrote[/] [link].ctt/source.json[/]\n[green]wrote[/] [link].ctt/target.json[/]\n", cwd))
    summary = Regex.escape(styled("[green bold]ran[/] 2 sheets into 2 files ", cwd))
    actual.errors.should match(/\A#{summary}\e\[90min \d+\.\d ms\e\[39m\n\z/)
  end

  it "says so when a run exports nothing" do
    cwd = project_with("@source schema {\n  parent { id: string; }\n}\n")

    actual = cli([] of String, cwd)

    nothing = Regex.escape("; nothing exported (@export adds source)")
    actual.errors.should match(/\Aran 1 sheet into 0 files in \d+\.\d ms#{nothing}\n\z/)
  end

  it "writes inside an out-dir relative to its sheet, with no custom attribute" do
    cwd = project_with(<<-SHEET)
      @require "./sheets/config";

      @source schema {
        parents: parent*;
        parent { id: string; }
      }

      @target schema {
        outers: outer*;
        outer { name: string?; }
      }

      @source tree { "parents": [{ "id": "P" }] }

      @map { :root { outers: select(parent); } }

      @target { outer { --page: "p"; } }

      @export target tree "target.json";
      SHEET
    Dir.mkdir_p(cwd / "sheets")
    File.write(cwd / "sheets" / "config.ctts", "@config { out-dir: \"../out\"; }\n")

    actual = cli([] of String, cwd)

    actual.code.should eq(0)
    JSON.parse(File.read(cwd / "out" / "target.json")).should eq(JSON.parse(%({"outers": [{}]})))
  end

  it "fails a target build deeper than --max-depth, hinting at a higher one" do
    cwd = project_with(<<-SHEET)
      @source schema {
        parents: parent*;
        parent { id: string; }
      }

      @target schema {
        boxes: box*;
        box { inner: box?; }
      }

      @source tree { "parents": [{ "id": "P" }] }

      @map { :root { boxes: select(parent); } }

      @target {
        box { inner: auto; }
        box box box { inner: none; }
      }
      SHEET

    cli(["--dry"], cwd).code.should eq(0)

    actual = cli(["--dry", "--max-depth", "2"], cwd)

    actual.code.should eq(1)
    actual.errors.should eq(
      "main.ctts:16:9: error: the build goes deeper than 2 levels [max-depth-reached]\n" \
      "16 |   box { inner: auto; }\n" \
      "   |         ^\n" \
      "  hint: cttt --max-depth 4\n",
    )
  end

  it "names a given entry sheet in its hints" do
    cwd = scratch_dir
    File.write(cwd / "theme.ctts", <<-SHEET)
      @source schema {
        parents: parent*;
        parent { id: string; note: string?; }
      }

      @source tree { "parents": [{ "id": "P" }] }

      @source { parent#none { note: "x"; } }
      SHEET

    actual = cli(["./theme.ctts", "--dry"], cwd)

    actual.errors.should contain("  hint: cttt ./theme.ctts inspect source theme.ctts:8:11 --misses\n")
  end

  it "names a given entry sheet in a deeper --max-depth hint" do
    cwd = scratch_dir
    File.write(cwd / "theme.ctts", <<-SHEET)
      @source schema { parents: parent*; parent { id: string; } }

      @target schema { boxes: box*; box { inner: box?; } }

      @source tree { "parents": [{ "id": "P" }] }

      @map { :root { boxes: select(parent); } }

      @target { box { inner: auto; } box box box { inner: none; } }
      SHEET

    actual = cli(["./theme.ctts", "--dry", "--max-depth", "2"], cwd)

    actual.errors.should contain("  hint: cttt ./theme.ctts --max-depth 4\n")
  end

  it "names a given --lib in its hints" do
    cwd = scratch_dir
    File.write(cwd / "theme.ctts", <<-SHEET)
      @source schema {
        parents: parent*;
        parent { id: string; note: string?; }
      }

      @source tree { "parents": [{ "id": "P" }] }

      @source { parent#none { note: "x"; } }
      SHEET
    Dir.mkdir_p(cwd / "shared")

    actual = cli(["./theme.ctts", "--dry", "--lib", "shared"], cwd)

    actual.errors.should contain("  hint: cttt ./theme.ctts inspect source theme.ctts:8:11 --misses --lib shared\n")
  end
end
