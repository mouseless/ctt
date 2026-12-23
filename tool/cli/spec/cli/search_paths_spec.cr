require "../spec_helper"

describe "cttt search paths" do
  it "imports a bare path from a --lib folder" do
    cwd = project_with(%(@require "acme/theme";\n\n@import source schema "acme/source.schema.json";\n))
    search = scratch_dir
    Dir.mkdir_p(search / "acme")
    File.write(search / "acme" / "theme.ctts", "@source !optional {\n  parent { flag: true; }\n}\n")
    File.write(search / "acme" / "source.schema.json", SOURCE_SCHEMA_JSON)

    actual = cli(["--lib", search.to_s], cwd)

    actual.code.should eq(0)
  end

  it "searches --lib before CTT_LIB" do
    cwd = project_with(%(@require "acme/theme";\n))
    lib_folder, env_folder = scratch_dir, scratch_dir
    [lib_folder, env_folder].each do |folder|
      Dir.mkdir_p(folder / "acme")
      File.write(folder / "acme" / "theme.ctts", "unknown-block\n")
    end
    ENV["CTT_LIB"] = env_folder.to_s

    actual = cli(["--lib", lib_folder.to_s], cwd)

    shown = Path[lib_folder / "acme" / "theme.ctts"].relative_to(cwd).to_posix
    actual.errors.should start_with("#{shown}:1:1: error:")
  ensure
    ENV.delete("CTT_LIB")
  end

  it "searches each folder of CTT_LIB" do
    cwd = project_with(%(@require "acme/theme";\n))
    first, second = scratch_dir, scratch_dir
    Dir.mkdir_p(second / "acme")
    File.write(second / "acme" / "theme.ctts", "unknown-block\n")
    ENV["CTT_LIB"] = [first, second].join(Process::PATH_DELIMITER)

    actual = cli([] of String, cwd)

    actual.errors.should start_with("#{Path[second / "acme" / "theme.ctts"].relative_to(cwd).to_posix}:1:1: error:")
  ensure
    ENV.delete("CTT_LIB")
  end

  it "reads an absolute import path as is" do
    schema = scratch_dir / "source.schema.json"
    File.write(schema, SOURCE_SCHEMA_JSON)
    cwd = project_with(%(@import source schema "#{schema.to_posix}";\n\n@source {\n  parent {}\n}\n))

    actual = cli([] of String, cwd)

    actual.code.should eq(0)
  end

  it "hints where to add a search path when a bare require finds nothing" do
    cwd = project_with(%(@require "acme/theme";\n))

    actual = cli([] of String, cwd)

    actual.errors.should eq(
      "main.ctts:1:10: error: no file 'acme/theme' in the search paths [missing-file]\n" \
      "1 | @require \"acme/theme\";\n" \
      "  |          ^\n" \
      "  hint: add a search path with --lib or CTT_LIB\n",
    )
  end
end
